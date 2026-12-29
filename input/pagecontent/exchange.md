This page contains the rules for the exchange between the data user and HINQ ION.

### Overview

#### Exchange Pattern: Gericht Bevragen

Every exchange in this pilot uses the pattern "gericht bevragen", which means targeted querying. The
data user already has the patient in context and knows that the data holder has data. It requests the
data directly from that data holder. The Ministry of Health describes the pattern in the Dutch
[Whitepaper Communicatiepatronen](https://www.datavoorgezondheid.nl/documenten/2025/07/14/whitepaper-communicatiepatronen-vws).

#### Principles

- The exchange uses did:web and Verifiable Credentials. This is commonly called "Nuts v6".
- The data holder offers FHIR R4 APIs. The
  [CapabilityStatement](CapabilityStatement-HINQIONDataHolder.html) describes what they support.
- In this guide, "data holder" means HINQ ION. HINQ ION is a gateway to the source systems of the
  source organizations. See
  [Participating Parties and Roles](index.html#participating-parties-and-roles).

#### Exchange Flow

A data exchange consists of the following steps:

1. **Access token request.** The data user requests an access token for one specific patient. It
   authenticates at organization and person level and supplies the patient's BSN in a
   `BsnCredential`. The token is bound to that patient. See
   [Identification and Authentication](#identification-and-authentication) and
   [BsnCredential](#bsncredential).
2. **Data request.** The data user requests the patient's data, for example
   `GET {fhir_base}/Observation`. See [Data Request](#data-request).

The [patient search](transactions.html#patient-search) on BSN is optional. The access token already
identifies the patient, so the data user does not need to find the patient first. It only uses the
search to retrieve the `Patient` resource itself.

The data holder performs three access checks. The details are in [Access Control](#access-control).

| Check | At the token request | At every FHIR request |
|-------|:--:|:--:|
| The organization credentials match the presentation definition | ✓ | |
| The access rules are met | | ✓ |
| Explicit patient consent is present | | ✓ |

[Connection Details](integration.html#connection-details) lists the endpoints and other values that a
data user needs.

### Addressing

**In this pilot, addressing is out of scope.** The data user does not discover the endpoints. HINQ
gives them to the data user, and the data user configures them as fixed values:

- **FHIR base URL.** HINQ ION has one FHIR base URL for all source organizations.
- **Authorization servers.** Every source organization has its own authorization server at HINQ ION.
  HINQ gives the data user a list of the source organizations, with the authorization server URL of
  each. Every environment has its own list.

The data user requests the access token from the authorization server of the source organization
that holds the data. An access token is valid for one source organization.

**Why no discovery.** There is one known data holder, HINQ ION, and the number of participants is very
small. A discovery service adds significant technical complexity and has little benefit at this
scale. In the future, a registry such as the Landelijk Register Zorgaanbieders, or LRZa, can replace
the list.

### Identification and Authentication

Authentication gives the parties in a data exchange a verifiable identity. It works at three levels:

- **Healthcare organizations** are authenticated by their URA.
- **Healthcare professionals** are authenticated by the data user. The data user passes their
  identity on to the data holder.
- **Vendor organizations** are authenticated at the transport layer with mTLS. See
  [Network Security](#network-security).

The first two levels use the standard Nuts processes based on did:web.

#### Healthcare Organization

##### Required Credentials

The data user presents the following credentials of its organization:

| Credential | Purpose |
|------------|---------|
| **URA Credential** | The primary organization identifier. |
| **Zorgaanbiedertype Credential** | Expresses which type of healthcare organization the data user is. Its technical name is `HealthcareProviderRoleTypeCredential`. The data holder needs it for the consent check. |
| **X509Credential** | An alternative to the URA Credential. It carries the URA from the organization's UZI server certificate. |

The Zorgaanbiedertype Credential is always required. An organization that already has an
`X509Credential` **MAY** present it instead of the URA Credential.

HINQ issues the URA and Zorgaanbiedertype Credentials in this pilot. It checks their content once,
before it issues them. [Issuance & Lifecycle](issuance.html) describes why HINQ is the issuer and how
an organization gets the credentials. [Credentials](credentials.html) specifies the content of all
credentials.

At the token request, the data holder checks that HINQ issued these two credentials, and that they
are not expired or revoked. It does not check their content against a register again.

#### Healthcare Professional

##### Employee Identity

Healthcare professionals are identified by their employee number. The organization of the
professional issues this number, and it is unique within that organization. A national identifier
and role are not yet available for all professionals.

The healthcare professional's identity **MUST** be federated from the data user to the data holder.
The data user does this by including a `NutsEmployeeCredential` in the access-token request. See
[Access Token Request](transactions.html#access-token-request) for an example.

The data user's system **MUST** supply all [fields](credentials.html#nutsemployeecredential) of the
credential. This lets the data holder meet its NEN 7513 audit logging obligations. The name and the
role do not identify the professional. The role is used for audit logging, not for access decisions.

The credential is **self-attested** by the data user's system, as in the Zorginzage authentication
approach for Nuts v6. The data user's application authenticates the professional in its own user
session and fills the fields from that session. The data holder trusts the data user to do this
correctly. This works today. It does not depend on national initiatives such as Dezi, which are not
yet in place.

##### No Interactive Challenge

The professional does not get an HTML challenge or a pop-up. This differs from the employee identity
means of Nuts v5, described in
[RFC019](https://nuts-foundation.gitbook.io/drafts/rfc/rfc019-employee-identity-means). There, the
professional confirmed their details on a hosted web page.

### Access Control

Access control follows the Zorginzage authorization model. It is based on fine-grained policies, not
on roles. A data user gets access when the request meets the access policies of the data holder. The
data holder checks this at the token request and at every FHIR request.

The policy decision point, or **PDP**, is the component of the data holder that checks every FHIR
request.

#### Token Request

The data user requests the access token from its own Nuts node. The request leads to a token only when
the data user presents all required credentials. Together, these credentials identify the
organization, the healthcare professional and the patient.

A *presentation definition* for the `ion_inzage` scope lists the required credentials. The data
holder's authorization server publishes it. The data user's Nuts node fetches it and builds a
Verifiable Presentation that satisfies it. The presentation definition requires:

- The organization credentials in [Required Credentials](#required-credentials). When the data user
  holds both an `X509Credential` and the URA Credential, its Nuts node presents the
  `X509Credential`. The data holder then uses the URA from the `X509Credential`.
- The `NutsEmployeeCredential`. See [Healthcare Professional](#healthcare-professional).
- The `BsnCredential`. See [BsnCredential](#bsncredential).

The presentation definition is part of a Nuts policy file in the
[`policy/`](https://github.com/formelio/nl-hinq-ion-inzage-ig/tree/main/policy) directory of this
repository. The data holder loads this file into its Nuts node.

At every FHIR request, the PDP introspects the token at the data holder's Nuts node. It then gets
the details from the credentials back. The PDP passes the patient's BSN on with the request. The
data holder records the employee number, name and role of the professional in its audit log. See
[Token Introspection](transactions.html#token-introspection) for all details the PDP gets.

##### BsnCredential

Every access token is bound to one patient. The data user binds the token by including a
[`BsnCredential`](credentials.html#bsncredential) with the patient's BSN in the access-token request.

The `BsnCredential` is self-attested. The data holder trusts the data user to provide the correct
BSN. It still checks the [consent](#consent) of this patient. [Conformance](#conformance) lists the
rules for the data user.

**Why patient-bound tokens.** By default in Nuts, and in Zorginzage, an access token is bound to the
organization and the use case. The data holder then derives the patient from each request. Nuts leaves
this choice to the use case. This use case binds every token to one patient for these reasons:

- **Smaller impact of misuse.** An organization-level token can be used for any patient at the data
  holder. A leaked or misused patient-bound token exposes only one patient.
- **Trusted patient context.** The patient is part of the signed token, not of the unsigned HTTP
  request. A tampered token is rejected.
- **Every patient access passes the authorization server.** The data user needs a new token for each
  patient. This gives the data holder one place to apply rate limits, logging and alerting.
- **No request-body inspection.** The patient search is a POST request with the BSN in the body. The
  PDP does not read request bodies. The token gives the PDP the BSN for every request, including the
  patient search.

#### Data Request

The PDP evaluates every FHIR request. This specification does not prescribe how the PDP implements the
access rules. It only requires that the PDP applies exactly these rules:

- The access token **MUST** contain all information listed in [Consent](#consent).
- The access token **MUST** be a DPoP token. Every request **MUST** carry a valid DPoP proof for
  the access token, the HTTP method and the URL of the request. See
  [DPoP Proof](transactions.html#dpop-proof).
- Patient context is mandatory. The access token **MUST** be bound to a patient. The PDP takes the
  patient's BSN from the token, not from the request.
- The data holder **MUST** only return data of the patient the access token is bound to. The data
  user does not have to identify the patient in the request. A request that identifies another
  patient returns no data.
- The data holder **MUST** only return data of the source organization that issued the access token.
  The `iss` claim identifies the source organization.
- Explicit patient consent **MUST** be checked before returning data. See [Consent](#consent).

**Why DPoP.** A Bearer token can be used by anyone who holds it. A DPoP token is bound to a key of
the data user's subject. A leaked token cannot be used without that key. Mutual TLS does not give
this protection, because the token is not bound to the client certificate.

#### Consent

Before the data holder releases data, it checks that the patient has given explicit consent for the
requested exchange. Which consent registry it consults is an implementation detail that the data user
does not need to know.

The data user **MUST** provide the following information for the consent check. The credentials of the
access-token request carry all of it.

| Information | Source |
|-------------|--------|
| The BSN of the patient | The `BsnCredential` |
| The URA of the data user's organization | The URA Credential or the `X509Credential` |
| The Zorgaanbiedertype of the data user's organization | The Zorgaanbiedertype Credential |
| The employee number of the healthcare professional | The `NutsEmployeeCredential` |

The data holder adds its own details to the consent check.

#### Audit Event Id

The data user and the data holder both log every access to patient data. The audit event id links
the entries in both audit logs that belong to the same action of the healthcare professional.

The data user sends the id in a `baggage` header, as defined in
[W3C Baggage](https://www.w3.org/TR/baggage/), with the key `audit.event.id`:

```text
baggage: audit.event.id=3f2c8a1e-6b4d-4e9a-9c1f-2a7d5e8b0c44
```

- Every FHIR request **MUST** carry the `baggage` header with an `audit.event.id`.
- One id stands for one action of the healthcare professional, such as opening a patient. All FHIR
  requests of that action carry the same id. These are the data requests, their pages and the
  optional patient search.
- The id **MUST** be a randomly generated UUID. This is version 4 as defined in
  [RFC 9562](https://www.rfc-editor.org/rfc/rfc9562), in its text form. Other versions, such as
  version 1, contain a timestamp or a system identifier. That makes the id predictable, which could
  help an attacker cover their tracks in the audit logs.
- The data holder rejects a request with `400 Bad Request` when the id is missing or is not a
  version 4 UUID.
- The id is the id of the matching event in the data user's own audit log.
- The data holder records the id with its own audit events of the request.

The token request does not carry the id, because it goes to the data user's own Nuts node.

#### Conformance

The data holder **MUST** enforce the access rules described in [Data Request](#data-request).

The data holder **MUST** support the requests in the
[CapabilityStatement](CapabilityStatement-HINQIONDataHolder.html). The data user **MUST** only use
those requests and their search parameters, and the `next` links of paged results. See
[Paging](transactions.html#paging).

The data user:

- **MUST** include a `NutsEmployeeCredential` in the access-token request.
- **MUST** request a separate access token for every patient.
- **MUST** include a `BsnCredential` with the patient's BSN in the access-token request.
- **MUST** send an [audit event id](#audit-event-id) with every FHIR request.
- **MUST** only request data for a patient with whom the healthcare professional has a treatment
  relationship. The data holder does not verify the treatment relationship. The data user remains
  responsible for it.

### Network Security

In the production and acceptance environments, vendor organizations **MUST** use mutual TLS based on
PKIoverheid certificates for the FHIR requests. Mutual TLS means that both the server and the client
authenticate. HINQ's FHIR endpoint has a PKIoverheid G1 server certificate. HINQ accepts any client
certificate issued under G1 or G4. See [Environments](integration.html#environments).

The traffic between the Nuts nodes does not need mutual TLS. The Nuts endpoints use server
certificates from a publicly trusted CA.

The national specifications for network security, called "Veilig Netwerk", are not yet finalized.
The current concept version prescribes PKIoverheid certificates. These are already widely in use by
vendors.
