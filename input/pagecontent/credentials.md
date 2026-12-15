This page contains the specification of the credentials of this use case: their types, fields,
meaning and format.

- How HINQ issues the organization credentials and keeps them up to date is described in
  [Issuance & Lifecycle](issuance.html).
- How a data user loads the credentials and presents them with its Nuts node is described in
  [Integration](integration.html).
- Where the credentials are used is described in
  [Identification and Authentication](exchange.html#identification-and-authentication).

### Credential Overview

The data user presents all credentials in a single Verifiable Presentation when it requests an
access token. The organization credentials are held in the data user's wallet. The self-attested
credentials are created for every access-token request.

| Credential | Type | Required |
|------------|------|----------|
| URA Credential | `HinqUraCredential` | Yes, unless an `X509Credential` is presented |
| AGB Credential | `HinqAgbCredential` | Always |
| Zorgaanbiedertype Credential | `HealthcareProviderRoleTypeCredential` | Always |
| X509Credential | `X509Credential` | No. It is an alternative to the URA Credential. |
| NutsEmployeeCredential | `NutsEmployeeCredential` | Always |
| HinqBsnCredential | `HinqBsnCredential` | Always |

Every credential has an issuer, a trust anchor and an authentic source:

- The **issuer** creates the credential and signs it with its key. The signature proves that the
  credential was not changed.
- The **trust anchor** vouches for the content, the way a certificate authority vouches for the
  identity in a certificate. The data holder accepts the content because it trusts this party.
- The **authentic source** is the register or system the content comes from.

| Credential | Issuer | Trust anchor | Authentic source | How the data holder knows whom to trust |
|------------|--------|--------------|------------------|------------------------------------------|
| URA Credential | HINQ | HINQ | UZI register | The presentation definition requires HINQ's DID as issuer. |
| AGB Credential | HINQ | HINQ | Vektis | The presentation definition requires HINQ's DID as issuer. |
| Zorgaanbiedertype Credential | HINQ | HINQ | Vektis | The presentation definition requires HINQ's DID as issuer. |
| X509Credential | The data user, with the key of its UZI server certificate | A CA of the UZI register | UZI register | The `did:x509` certificate chain must lead to a CA of the UZI register. |
| NutsEmployeeCredential and HinqBsnCredential | The data user | The data user | The data user's own system | Nobody else vouches for the content. The data holder trusts the data user. |

### Credential Specifications

The URA, AGB and Zorgaanbiedertype Credentials share the following specifications:

1. **Issuer.** HINQ issues the credentials with its `did:web` DID. This DID is not determined yet.
   The examples use the placeholder `did:web:example.hinq.nl`. The presentation definition only
   accepts these credentials when they are issued by this DID.
2. **Format.** HINQ issues the credentials as JWTs, in the `jwt_vc` format. They are signed with
   `ES256`, the algorithm of the EC P-256 key of HINQ's DID.
3. **Credential types.** The credential types are custom types. They are defined in a JSON-LD
   context. Its URL is not determined yet. The examples use the placeholder
   `https://example.hinq.nl/credentials/v1`. See [JSON-LD Context](#json-ld-context).
4. **Revocation status.** Every credential has a `credentialStatus` of type `StatusList2021Entry`,
   with `statusPurpose` set to `revocation`. It points to a status list that HINQ publishes. A
   verifier checks it.
5. **Validity.** The `exp` claim is at most one year after the `iat` claim.
6. **Structure.** The credentials differ only in `type` and `credentialSubject`. The following
   example shows the decoded header and payload of a complete URA Credential.

Header:

```json
{
  "alg": "ES256",
  "kid": "did:web:example.hinq.nl#key-1",
  "typ": "JWT"
}
```

Payload:

```json
{
  "iss": "did:web:example.hinq.nl",
  "sub": "did:web:example.vendor.nl:iam:organization-a",
  "jti": "did:web:example.hinq.nl#f3a1c2d4-5b6e-4f70-8a9b-0c1d2e3f4a5b",
  "iat": 1793491200,
  "nbf": 1793491200,
  "exp": 1825027200,
  "vc": {
    "@context": [
      "https://www.w3.org/2018/credentials/v1",
      "https://w3id.org/vc/status-list/2021/v1",
      "https://example.hinq.nl/credentials/v1"
    ],
    "type": ["VerifiableCredential", "HinqUraCredential"],
    "credentialSubject": {
      "id": "did:web:example.vendor.nl:iam:organization-a",
      "organization": {
        "ura": "12345678"
      }
    },
    "credentialStatus": {
      "id": "https://example.hinq.nl/statuslist/1#42",
      "type": "StatusList2021Entry",
      "statusPurpose": "revocation",
      "statusListIndex": "42",
      "statusListCredential": "https://example.hinq.nl/statuslist/1"
    }
  }
}
```

The `iat` and `nbf` claims are the issuance date, 2026-11-01. The `exp` claim is the expiration
date, 2027-11-01.

#### URA Credential

The URA Credential carries the URA number of the data user's organization. The URA is the primary
organization identifier in this use case.

| Field | Value |
|-------|-------|
| `type` | `HinqUraCredential` |
| `credentialSubject.organization.ura` | The URA number of the organization |

URA stands for UZI-Register Abonneenummer. Its OID is `2.16.528.1.1007.3.3`. The URA is used as the
organization identifier for the following reasons:

- Identification by URA conforms to the national information model for healthcare organizations.
  This model is the Zorginformatiebouwsteen Zorgaanbieder, published on
  [zibs.nl](https://zibs.nl/wiki/Zorgaanbieder-v3.6(2024NL)).
- The URA number is issued by a public organization, the CIBG.

See the complete example in [Credential Specifications](#credential-specifications).

#### AGB Credential

The AGB Credential carries the AGB code of the data user's organization. The data holder uses it
to identify the requesting organization towards the source systems.

| Field | Value |
|-------|-------|
| `type` | `HinqAgbCredential` |
| `credentialSubject.organization.agb` | The AGB code of the organization |

```json
{
  "type": ["VerifiableCredential", "HinqAgbCredential"],
  "credentialSubject": {
    "id": "did:web:example.vendor.nl:iam:organization-a",
    "organization": {
      "agb": "01234567"
    }
  }
}
```

#### Zorgaanbiedertype Credential

The Zorgaanbiedertype Credential expresses which type of healthcare organization the data user is.
The data holder needs it for the consent check. Filtering the data by organization type is future
work. It is not defined in this version, so every organization type gets the same dataset.

The credential follows the `HealthcareProviderRoleTypeCredential` of the
[Nuts credential catalog](https://github.com/nuts-foundation/nl-generic-functions-ig/blob/main/input/pagecontent/credential-catalog.md).
It has the same type, attribute and code system. The catalog expects a trusted authority as issuer.
In this pilot, HINQ is that issuer.

| Field | Value |
|-------|-------|
| `type` | `HealthcareProviderRoleTypeCredential` |
| `credentialSubject.roleCodeNL` | A code from the OrganisatieTypeCodelijst |

The code comes from the OrganisatieTypeCodelijst of the
[zib Zorgaanbieder](https://zibs.nl/wiki/Zorgaanbieder-v3.6(2024NL)). Its value set OID is
`2.16.840.1.113883.2.4.3.11.60.40.2.17.2.3`. The codes come from the code system RoleCodeNL. Its OID
is `2.16.840.1.113883.2.4.15.1060`. Examples are `Z3` for a huisartspraktijk and `V4` for a
ziekenhuis.

```json
{
  "type": ["VerifiableCredential", "HealthcareProviderRoleTypeCredential"],
  "credentialSubject": {
    "id": "did:web:example.vendor.nl:iam:organization-a",
    "roleCodeNL": "Z3"
  }
}
```

#### X509Credential

The `X509Credential` is a standard Nuts credential. It is specified in
[RFC023](https://nuts-foundation.gitbook.io/drafts/rfc/rfc023-x509credential). It represents the
organization's UZI server certificate as a Verifiable Credential. HINQ does not issue it. A data user
that already has a UZI server certificate can present it instead of the URA Credential.

The credential differs from the HINQ-issued credentials in the following ways:

- **Issuer.** The organization signs the credential with the private key of its UZI server
  certificate. The `issuer` of the credential is a `did:x509` DID derived from that certificate. The
  trust anchor is a CA of the UZI register, and the authentic source is the UZI register. See
  [Credential Overview](#credential-overview).
- **Format.** The credential is in JWT format. Its proof is verified with the public key of the
  certificate.
- **Trust.** The data holder accepts the credential when the certificate chain leads to a CA of the
  UZI register. The certificate chain is checked for revocation.
- **Content.** The `credentialSubject` only contains attributes of the certificate. The URA is taken
  from the `otherName` field of the certificate's subject alternative name.
- **No AGB.** The `otherName` field has a place for an AGB code, but it is optional. It can be
  missing or all zeros. The data holder never uses an AGB from the `X509Credential`. The AGB always
  comes from the AGB Credential.
- **Validity.** The credential cannot be valid longer than the certificate.
- **Precedence.** A data user can hold both an `X509Credential` and the URA Credential. In that
  case, the `X509Credential` is presented, and the data holder uses the URA from the
  `X509Credential`.

The following example shows the `credentialSubject` of the decoded JWT:

```json
{
  "credentialSubject": {
    "id": "did:web:example.vendor.nl:iam:organization-a",
    "subject": {
      "O": "Huisartsenpraktijk Voorbeeld",
      "L": "Groningen"
    },
    "san": {
      "otherName": "<otherName value of the UZI server certificate>"
    }
  }
}
```

### Self-Attested Credentials

The `NutsEmployeeCredential` and the `HinqBsnCredential` are not issued by HINQ and are not stored
in a wallet. The data user's system creates them for every access-token request. Their issuer is the
DID of the data user's organization. They carry no signature of their own. They are part of the
Verifiable Presentation of the access-token request, and the signature of that presentation
protects them. An example request is shown in
[Access Token Request](transactions.html#access-token-request).

[Issuance & Lifecycle](issuance.html) does not apply to these credentials.

#### NutsEmployeeCredential

The `NutsEmployeeCredential` identifies the healthcare professional who makes the request. The data
user's system fills its fields from the professional's authenticated user session. Why the
credential is needed is described in [Healthcare Professional](exchange.html#healthcare-professional).

| Field | Value |
|-------|-------|
| `type` | `NutsEmployeeCredential` |
| `credentialSubject.identifier` | A unique identifier of the professional within the organization. Examples are an e-mail address or an employee number. |
| `credentialSubject.name` | The name of the professional |
| `credentialSubject.roleName` | The role of the professional |

```json
{
  "type": ["VerifiableCredential", "NutsEmployeeCredential"],
  "credentialSubject": {
    "identifier": "j.doe@example.nl",
    "name": "John Doe",
    "roleName": "Nurse"
  }
}
```

#### HinqBsnCredential

The `HinqBsnCredential` binds the access token to one patient. The data user requests a separate
access token for every patient. The name comes from the
[HINQ JSON-LD context](#json-ld-context) that defines the credential type. HINQ does not issue it.
The data user's system self-attests it. Why the token is bound to a patient is described in
[HinqBsnCredential](exchange.html#hinqbsncredential).

| Field | Value |
|-------|-------|
| `type` | `HinqBsnCredential` |
| `credentialSubject.bsn` | The BSN of the patient |

```json
{
  "type": ["VerifiableCredential", "HinqBsnCredential"],
  "credentialSubject": {
    "bsn": "123456782"
  }
}
```

### JSON-LD Context

The `HinqUraCredential`, `HinqAgbCredential`, `HealthcareProviderRoleTypeCredential` and
`HinqBsnCredential` are not defined in the standard Nuts JSON-LD context. HINQ publishes a JSON-LD context that defines these types and their fields.

The context file is
[`hinq-credentials-v1.jsonld`](https://github.com/formelio/nl-hinq-ion-inzage-ig/blob/main/jsonld/hinq-credentials-v1.jsonld)
in the `jsonld/` directory of this repository. Its URL is not determined yet. The file and the
examples use the placeholder `https://example.hinq.nl/credentials/v1`. The credentials name this
URL in their `@context`, so their types and fields have a defined meaning.

The HINQ-issued credentials and the presentation are JWTs. A JWT signature is computed over the
encoded JSON, so a verifier does not need to process the context to check the signature.
