This page shows an example of every request and response between the data user and the data holder.
[Exchange Architecture](exchange.html) describes why these interactions are needed.

The examples use the following placeholders:

- `{nuts_internal}` is the internal interface of a Nuts node. The data user calls its own node. The
  data holder's PDP calls the data holder's node.
- `{subject_id}` is the subject of the data user on its Nuts node.
- `<source-organization>` is the subject of the source organization on the data holder's Nuts node.
  See [Addressing](exchange.html#addressing).
- `{fhir_base}` is HINQ's FHIR base URL. See
  [Connection Details](integration.html#connection-details).

### Overview

The sequence diagram shows a data user retrieving data for one patient.

<style>
  .sequence-diagram svg { max-width: 100% !important; height: auto !important; }
</style>
<div class="sequence-diagram">{% include sequence-diagram-pull.svg %}</div>

| Participant | Role |
|-------------|------|
| Healthcare professional | Uses the data user application. |
| Data user application | The Rivo-Noord viewer. It authenticates the healthcare professional and makes all requests. |
| Data user's Nuts node | Holds the organization credentials, requests the access token and creates the DPoP proofs. |
| Data holder's Nuts node | The authorization server. It issues the access token, introspects it and validates the DPoP proofs. |
| PDP | The data holder's policy decision point. It checks every FHIR request. |
| HINQ ION service | Receives the FHIR requests that the PDP allows. It acts as a proxy and retrieves the data from the source organizations. It handles the authorization towards those organizations. |
| Source system | The system of a source organization that stores the data. |

The interaction has three steps:

1. **Log in.** The healthcare professional logs in to the data user application. The application
   keeps the details it needs for the `NutsEmployeeCredential`.
2. **[Access Token Request](#access-token-request).** The data user requests an access token for one
   patient.
3. **[Data Request](#data-request).** The data user requests the patient's data.

The [Patient Search](#patient-search) is optional.

Before every FHIR request, the data user creates a [DPoP Proof](#dpop-proof). The PDP then checks the
token and the proof. See [Token Introspection](#token-introspection). [Errors](#errors) lists the
responses to a rejected request.

### Access Token Request

The data user requests the access token from its own Nuts node. Its Nuts node fetches the
presentation definition for the `ion_inzage` scope from the data holder's authorization server. It
then presents the organization credentials from its wallet together with the credentials in the
request body.

**Request**

```http
POST {nuts_internal}/internal/auth/v2/{subject_id}/request-service-access-token HTTP/1.1
Content-Type: application/json

{
  "authorization_server": "https://<data-holder-node>/oauth2/<source-organization>",
  "scope": "ion_inzage",
  "token_type": "DPoP",
  "credentials": [
    {
      "@context": [
        "https://www.w3.org/2018/credentials/v1",
        "https://nuts.nl/credentials/v1"
      ],
      "type": ["VerifiableCredential", "NutsEmployeeCredential"],
      "credentialSubject": {
        "identifier": "100234",
        "name": "John Doe",
        "roleName": "Nurse"
      }
    },
    {
      "@context": [
        "https://www.w3.org/2018/credentials/v1",
        "https://hinq.nl/credentials/v1"
      ],
      "type": ["VerifiableCredential", "BsnCredential"],
      "credentialSubject": {
        "bsn": "123456782"
      }
    }
  ]
}
```

**Response**

```http
HTTP/1.1 200 OK
Content-Type: application/json

{
  "access_token": "<access token>",
  "token_type": "DPoP",
  "dpop_kid": "did:web:example.vendor.nl:iam:organization-a#<key id>",
  "expires_in": 900,
  "scope": "ion_inzage"
}
```

**Rules**

- The request **MUST** contain a `NutsEmployeeCredential` and a `BsnCredential`. See
  [Self-Attested Credentials](credentials.html#self-attested-credentials) for their fields.
- The data user **MUST** request a separate access token for every patient.
- The data user **MUST** request a DPoP token, with `"token_type": "DPoP"`. The data holder rejects
  a Bearer token.
- The request body does not contain the organization credentials. The Nuts node takes them from the
  wallet.

### DPoP Proof

Before every FHIR request, the data user asks its own Nuts node for a DPoP proof. The proof is valid
for one request, with one HTTP method and one URL. `{dpop_kid}` in the path is the `dpop_kid` from
the token response, URL-encoded.

**Request**

```http
POST {nuts_internal}/internal/auth/v2/dpop/{dpop_kid} HTTP/1.1
Content-Type: application/json

{
  "htm": "POST",
  "htu": "{fhir_base}/Patient/_search",
  "token": "<access token>"
}
```

**Response**

```http
HTTP/1.1 200 OK
Content-Type: application/json

{
  "dpop": "<DPoP proof>"
}
```

**Rules**

- The data user **MUST** create a new DPoP proof for every FHIR request.
- `htm` **MUST** be the HTTP method of the request. `htu` **MUST** be the URL of the request
  without query parameters.
- The data user sends the access token as `Authorization: DPoP <access token>` and the proof as
  `DPoP: <DPoP proof>`.

### Token Introspection

At every FHIR request, the PDP introspects the access token at the data holder's Nuts node. The
response contains the claims that the [policy](https://github.com/formelio/nl-hinq-ion-inzage-ig/tree/main/policy)
defines. The PDP uses them for the access rules and the consent check.

**Request**

```http
POST {nuts_internal}/internal/auth/v2/accesstoken/introspect HTTP/1.1
Content-Type: application/x-www-form-urlencoded

token=<access token>
```

**Response**

```http
HTTP/1.1 200 OK
Content-Type: application/json

{
  "active": true,
  "iss": "https://<data-holder-node>/oauth2/<source-organization>",
  "client_id": "https://<data-user-node>/oauth2/<subject>",
  "scope": "ion_inzage",
  "iat": 1793606400,
  "exp": 1793607300,
  "organization_id": "did:web:example.vendor.nl:iam:organization-a",
  "organization_ura": "12345678",
  "healthcare_provider_role_type": "Z3",
  "employee_identifier": "100234",
  "employee_name": "John Doe",
  "employee_role": "Nurse",
  "patient_bsn": "123456782",
  "cnf": {
    "jkt": "<thumbprint of the data user's DPoP key>"
  }
}
```

The example shows the claims for the HINQ-issued credentials. With an `X509Credential`, the response
also has `organization_name` and `organization_city`. The Nuts node also returns the presented
credentials, which the example leaves out.

The `iss` claim is the authorization server that issued the token. It identifies the source
organization.

The `cnf.jkt` claim is the thumbprint of the key the access token is bound to. The PDP **MUST**
reject a token without `cnf.jkt`, because it is not a DPoP token.

**DPoP proof validation**

After the introspection, the PDP validates the DPoP proof of the request at the data holder's Nuts
node:

```http
POST {nuts_internal}/internal/auth/v2/dpop/validate HTTP/1.1
Content-Type: application/json

{
  "dpop_proof": "<DPoP proof>",
  "method": "POST",
  "thumbprint": "<cnf.jkt from the introspection response>",
  "token": "<access token>",
  "url": "{fhir_base}/Patient/_search"
}
```

```http
HTTP/1.1 200 OK
Content-Type: application/json

{
  "valid": true
}
```

The Nuts node checks the signature, the method, the URL, the thumbprint, the access token hash and
the uniqueness of the proof. When the proof is invalid, the response has `"valid": false` and a
`reason`.

### Patient Search

The patient search is optional. The data user searches by BSN to retrieve the `Patient` resource. The
data requests do not need the result. The search can also return the huisarts and the
huisartsenpraktijk. See [Patient](dataset.html#patient) in the Dataset.

**Rules**

- The search **MUST** follow [IHE PDQm ITI-78](https://profiles.ihe.net/ITI/PDQm/ITI-78.html).
- The search **MUST** be on BSN, with `identifier.system` `http://fhir.nl/fhir/NamingSystem/bsn`.
- The search **MUST** use POST. GET-based search is not allowed.
- The BSN in the search **MUST** be the BSN the access token is bound to. The data holder searches
  by the BSN in the access token. A search for another BSN returns `200 OK` with an empty Bundle.
- The request carries an [audit event id](exchange.html#audit-event-id).

**Request**

```http
POST {fhir_base}/Patient/_search HTTP/1.1
Authorization: DPoP <access token>
DPoP: <DPoP proof>
baggage: audit.event.id=3f2c8a1e-6b4d-4e9a-9c1f-2a7d5e8b0c44
Content-Type: application/x-www-form-urlencoded

identifier=http://fhir.nl/fhir/NamingSystem/bsn|123456782
```

**Response**

```http
HTTP/1.1 200 OK
Content-Type: application/fhir+json

{
  "resourceType": "Bundle",
  "type": "searchset",
  "total": 1,
  "entry": [
    {
      "fullUrl": "{fhir_base}/Patient/patient-123",
      "resource": {
        "resourceType": "Patient",
        "id": "patient-123",
        "identifier": [
          {
            "system": "http://fhir.nl/fhir/NamingSystem/bsn",
            "value": "123456782"
          }
        ]
      },
      "search": { "mode": "match" }
    }
  ]
}
```

The PDP checks consent before the search is executed. A search for a patient without consent gets a
`403`, whether or not the data holder knows the patient. When the patient has consent but no patient
matches, the response is `200 OK` with an empty Bundle.

### Data Request

The data user requests the patient's data. It reuses the access token for all requests for this
patient. [Data Request](exchange.html#data-request) in Exchange Architecture describes the access
rules.

**Rules**

- The request does not need a patient parameter. A data user **MAY** add `patient={id}` with the
  patient's logical id from the patient search. The data holder retrieves the data by the BSN in the
  access token. When the id does not belong to that patient, the response is `200 OK` with an empty
  Bundle.
- Every request carries an [audit event id](exchange.html#audit-event-id).
- Only searches are allowed. Read requests on a single resource, such as
  `GET {fhir_base}/Observation/{id}`, are not supported.
- Only the resource types, search parameters and includes in the
  [CapabilityStatement](CapabilityStatement-HINQIONDataHolder.html) are allowed.

**Request**

[Dataset](dataset.html) lists the request for every data element. The example requests the
patient's observations.

```http
GET {fhir_base}/Observation HTTP/1.1
Authorization: DPoP <access token>
DPoP: <DPoP proof>
baggage: audit.event.id=3f2c8a1e-6b4d-4e9a-9c1f-2a7d5e8b0c44
Accept: application/fhir+json
```

**Response**

```http
HTTP/1.1 200 OK
Content-Type: application/fhir+json

{
  "resourceType": "Bundle",
  "type": "searchset",
  "total": 1,
  "entry": [
    {
      "fullUrl": "{fhir_base}/Observation/observation-1",
      "resource": {
        "resourceType": "Observation",
        "id": "observation-1",
        "status": "final",
        "category": [
          {
            "coding": [
              {
                "system": "http://terminology.hl7.org/CodeSystem/observation-category",
                "code": "vital-signs"
              }
            ]
          }
        ],
        "code": {
          "coding": [
            {
              "system": "http://loinc.org",
              "code": "29463-7",
              "display": "Body weight"
            }
          ]
        },
        "subject": { "reference": "Patient/patient-123" },
        "effectiveDateTime": "2026-10-01",
        "valueQuantity": {
          "value": 72,
          "unit": "kg",
          "system": "http://unitsofmeasure.org",
          "code": "kg"
        }
      },
      "search": { "mode": "match" }
    }
  ]
}
```

### Paging

The data holder **MAY** return the results of a search in pages. A page is a Bundle with a link of the
relation type `next`:

```json
"link": [
  { "relation": "self", "url": "{fhir_base}/Observation" },
  { "relation": "next", "url": "{fhir_base}/Observation?<paging parameters>" }
]
```

**Rules**

- The data user **MUST** follow a `next` link to get all results. It **MUST** use the URL unchanged.
- The data user **MUST** create a new DPoP proof for each page. The `htu` is the URL of the `next`
  link without query parameters.
- The paging parameters in a `next` link are set by the data holder. They are allowed, although the
  CapabilityStatement does not list them. A data user **MUST NOT** add them itself.
- When the access token expires while paging, the data user requests a new token and continues with
  the `next` link.

### Errors

**Access token request.** The data user's Nuts node returns an error in two cases. The wallet does not
hold credentials that match the presentation definition, or the data holder's authorization server
rejects the presentation. The format of the error is described in the Nuts node [auth v2 API documentation](https://nuts-node.readthedocs.io/en/stable/pages/integrating/api.html).

**FHIR requests.** The data holder rejects a patient search or data request with one of the
following status codes:

| Status | When |
|--------|------|
| `400 Bad Request` | The request does not follow the rules of the transaction or the CapabilityStatement. Examples are a GET-based patient search, a patient search that is not on BSN, a request without a valid `audit.event.id`, a read request on a single resource, and a resource type or search parameter that the CapabilityStatement does not list. |
| `401 Unauthorized` | The access token is missing, invalid or expired. Introspection returns `"active": false`. The same applies when the DPoP proof is missing or invalid, or when the token is not a DPoP token. |
| `403 Forbidden` | The access token is valid, but the request does not meet the access rules. An example is a missing consent. |
| `500 Internal Server Error` | An unexpected error occurred at the data holder. An example is an error in its configuration. |
| `502 Bad Gateway` | A source system returned an invalid response. |
| `503 Service Unavailable` | The HINQ ION service or the consent check is temporarily not available. |
| `504 Gateway Timeout` | A source system did not respond in time. |

A `400`, `401` or `403` is not resolved by repeating the same request. After a `401`, the data user
requests a new access token or creates a new DPoP proof.

A `500` is usually not resolved by repeating the request. The data user contacts HINQ when the error
continues.

A `502`, `503` or `504` is temporary. The data user **MAY** retry the request with a new DPoP proof
after a delay. It **SHOULD** increase the delay with every retry.

The data user handles an error by the HTTP status code. The response body can be a FHIR
`OperationOutcome` with more information, but not every error response has one.

The examples below show the structure of the `OperationOutcome`. Their `diagnostics` texts are only
examples. The real texts can differ, so the data user **SHOULD NOT** depend on them.

For a `400`, the `OperationOutcome` says what is wrong with the request:

```http
HTTP/1.1 400 Bad Request
Content-Type: application/fhir+json

{
  "resourceType": "OperationOutcome",
  "issue": [
    {
      "severity": "error",
      "code": "invalid",
      "diagnostics": "Patient search must use POST"
    }
  ]
}
```

For a `401`, the response also has a `WWW-Authenticate` header with the `DPoP` scheme, as
described in [RFC 9449](https://www.rfc-editor.org/rfc/rfc9449#section-7.1). The `error` value tells
the data user what to do:

- `invalid_token`: the access token is invalid or expired. The data user requests a new access token.
- `invalid_dpop_proof`: the DPoP proof is invalid. The data user creates a new proof.

This is an example for an invalid access token:

```http
HTTP/1.1 401 Unauthorized
Content-Type: application/fhir+json
WWW-Authenticate: DPoP error="invalid_token"

{
  "resourceType": "OperationOutcome",
  "issue": [
    {
      "severity": "error",
      "code": "login",
      "diagnostics": "The access token is invalid or expired"
    }
  ]
}
```

For a `403`, the `OperationOutcome` does not say which access rule failed. This keeps consent
information from leaking to the data user:

```http
HTTP/1.1 403 Forbidden
Content-Type: application/fhir+json

{
  "resourceType": "OperationOutcome",
  "issue": [
    {
      "severity": "error",
      "code": "forbidden",
      "diagnostics": "Access denied"
    }
  ]
}
```

For a `503`, the code in the `OperationOutcome` is `transient`:

```http
HTTP/1.1 503 Service Unavailable
Content-Type: application/fhir+json
Retry-After: 30

{
  "resourceType": "OperationOutcome",
  "issue": [
    {
      "severity": "error",
      "code": "transient",
      "diagnostics": "The service is temporarily not available"
    }
  ]
}
```
