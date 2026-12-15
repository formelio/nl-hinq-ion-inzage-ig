This page contains the technical agreements for making HINQ ION data available. The content is
adapted from the Zorginzage 2026 building blocks so that this guide is self-contained. The HINQ ION
Inzage-specific choices are noted where they apply.

### Overview

#### Exchange Pattern: Gericht Bevragen

This exchange uses the communication pattern "gericht bevragen", which means targeted querying. The
data user already knows that data is present at the data holder. It requests the data from that data
holder and receives or retrieves it. The pattern is described in the
[Whitepaper Communicatiepatronen](https://www.datavoorgezondheid.nl/documenten/2025/07/14/whitepaper-communicatiepatronen-vws)
of the Ministry of Health. This whitepaper is in Dutch.

Every exchange in this pilot is gericht bevragen on a patient the data user already has in context.

#### Principles

- This specification makes use of did:web and verifiable credentials. This is commonly referred to as
  "Nuts v6".
- This specification makes use of FHIR R4 APIs. The data holder's capabilities are described in the
  [CapabilityStatement](CapabilityStatement-HINQIONDataHolder.html).
- HINQ ION is a gateway to the source systems of the source healthcare organizations. In this
  guide, "data holder" refers to HINQ ION. The data user only exchanges with HINQ ION, which
  retrieves the data from the source systems.

#### Exchange Flow

A data exchange consists of the following steps:

1. **Access token request.** The data user requests an access token for one specific patient. It
   authenticates at organization and person level and supplies the patient's BSN in a
   `HinqBsnCredential`. The token is bound to that patient. See
   [Identification and Authentication](#identification-and-authentication) and
   [HinqBsnCredential](#hinqbsncredential).
2. **Data request.** The data user requests the patient's data, for example
   `GET {fhir_base}/Observation`. The data holder returns only the data of the patient the access
   token is bound to. The data user does not have to identify the patient in the request.

The patient search on BSN is optional. The data user only needs it to retrieve the `Patient`
resource itself, with the huisarts and the huisartsenpraktijk.

The data holder performs three access checks. The details are in [Access Control](#access-control).

| Check | At the token request | At every FHIR request |
|-------|:--:|:--:|
| The organization credentials match the presentation definition | ✓ | |
| The access rules are met | | ✓ |
| Explicit patient consent is present | | ✓ |

The endpoints and other values a data user needs are listed in
[Connection Details](integration.html#connection-details).

### Addressing

Addressing would discover the FHIR base URL and the authorization server URL of a data holder.
**In this pilot, addressing is out of scope.** Instead, the data user is **assumed to already know
the data holder's endpoints**. The organization configures these endpoints as fixed values. There is
therefore no discovery step.

There is a single known data holder, HINQ ION, and the number of participants is very small. The
data user reaches every source organization through HINQ ION.
Hosting a discovery service is therefore not worthwhile. It is suboptimal and adds significant
technical complexity for little benefit at this scale.

### Identification and Authentication

Authentication establishes a verifiable identity for the parties in a data exchange. It works at
three levels:

- Healthcare organizations are authenticated by their URA.
- The identity of healthcare professionals is federated from the data user to the data holder.
- Vendor organizations are authenticated at the transport layer with mTLS. See
  [Network Security](#network-security).

Organization-level and professional-level authentication use the standard did:web-based Nuts
processes.

#### Healthcare Organization

##### Required Credentials

The requesting organization presents the following credentials. HINQ issues the URA, AGB and
Zorgaanbiedertype credentials. [Credentials & Issuance](credentials.html) describes how HINQ
verifies, issues and maintains them.

| Credential | Purpose | Verified against |
|------------|---------|------------------|
| **URA Credential** | The primary organization identifier. | ZorgAB |
| **AGB Credential** | An extra existence and match check. It confirms that the care provider exists and corresponds to the organization. | Vektis |
| **Zorgaanbiedertype Credential** | Expresses which type of healthcare organization the data user is. Its technical name is `HealthcareProviderRoleTypeCredential`. The data holder needs it for the consent check. | ZorgAB |
| **X509Credential** | A standard Nuts credential that represents the organization's UZI server certificate. The organization issues it to itself through a `did:x509` DID. It carries the URA from the certificate. HINQ does not issue it. | The UZI certificate chain |

An organization that already has an `X509Credential` **MAY** present it instead of the URA Credential
and the AGB Credential. The Zorgaanbiedertype Credential is always required. Filtering the data by
organization type is future work and is not defined in this version.

##### Why HINQ Acts as Issuer

There is no authoritative national issuer for these credentials today. The URA can be derived from a
UZI server certificate, but every vendor then has to obtain and manage its own certificate. For the
Zorgaanbiedertype, there is no issuer at all. HINQ therefore performs the checks and issues the
credentials for the pilot. As a non-profit care cooperation, it already performs these checks for
several hundred organizations across various care sectors. The role is handed over once an
authoritative alternative exists. Each credential is kept separate, so the switch can be made per
credential.

[Credentials & Issuance](credentials.html) describes how an organization obtains the credentials and
how validity, renewal and revocation work.

#### Healthcare Professional

##### Employee Identity

Healthcare professionals are identified using a local employee identifier. The local employee name
and local employee role are added as non-identifying attributes. The role is used for audit
logging, not for access decisions. All professionals have a local employee number. A national
healthcare professional identifier and role are not yet available for all professionals.

The healthcare professional's identity **MUST** be federated from the data user to the data holder.
The data user does this by including a `NutsEmployeeCredential` in the access-token request. The
request body is shown in [Access Token Request](transactions.html#access-token-request).

The `NutsEmployeeCredential` is **self-attested** by the data user's system. This is in line with the
Zorginzage authentication approach in Nuts v6. The data user's application authenticates the
professional in its own user session. It fills the credential fields from that session. The data
user's system **MUST** supply all fields. This lets the data holder meet its NEN 7513 audit logging
obligations. The fields are listed in
[NutsEmployeeCredential](credentials.html#nutsemployeecredential). The approach works today. It does
not depend on national initiatives such as Dezi, which are not yet in place.

##### Implementation

**No interactive challenge.** The credential is built from the data user's own authenticated session.
There is explicitly no HTML challenge or pop-up. This differs from the previous Nuts v5 employee
identity means, described in
[RFC019](https://nuts-foundation.gitbook.io/drafts/rfc/rfc019-employee-identity-means). That approach
hosted a web page for the professional to confirm their details. Under the self-attested model, the
data user is trusted to have authenticated the professional and checked the supplied fields.

The data user passes the credential directly in the `request-service-access-token` call. See
[Self-Attested Credentials](credentials.html#self-attested-credentials). The application therefore
does **not** need to render an HTML page from its Nuts node to obtain the token. The exact
request/response shape and API details are in the Nuts node
[auth v2 API documentation](https://nuts-node.readthedocs.io/en/stable/pages/integrating/api.html)
and on the [Requesting Access](https://wiki.nuts.nl/books/implementing-a-nuts-use-case/page/requesting-access-outbound)
wiki page.

### Access Control

This specification follows the Zorginzage authorization model. This is a fine-grained, policy-based
access model rather than a role-based model. Whether a data user gets access depends on whether the
request passes the access policies of the data holder.

Access is gated in two places: at the token request and at the data request.

#### Token Request

The data user requests the access token from its own Nuts node. The access-token request contains
the organization credentials, a `NutsEmployeeCredential` and a `HinqBsnCredential`. Together, they
identify the requesting organization, the healthcare professional and the patient.

A *presentation definition* bound to the `ion_inzage` scope demands these credentials. The data
holder's authorization server publishes this presentation definition. The data user's Nuts node
fetches it and builds a Verifiable Presentation that satisfies it. Only then is a token issued. The
presentation definition requires:

- The organization identity, from either an `X509Credential` or the URA Credential and the AGB
  Credential. If the data user holds both, its Nuts node presents the `X509Credential`.
- The Zorgaanbiedertype Credential.
- The `NutsEmployeeCredential`.
- The `HinqBsnCredential`.

The presentation definition is published as a Nuts policy file in the
[`policy/`](https://github.com/formelio/nl-hinq-ion-inzage-ig/tree/main/policy) directory of this
repository. The data holder loads it into its Nuts node.

##### Organization Credentials

The data user must present the [required credentials](#required-credentials). Their fields are
described in [Credentials & Issuance](credentials.html#credential-specifications). When the PDP
introspects the token, it gets the URA and the Zorgaanbiedertype back. With the HINQ-issued
credentials, it also gets the AGB. The PDP uses the URA
and the Zorgaanbiedertype for the consent check. See [Consent](#consent).

##### NutsEmployeeCredential

This credential federates the identity of the healthcare professional to the data holder. The data
user's system self-attests it. [Healthcare Professional](#healthcare-professional) describes why it
is needed and how the data user fills it.

When the PDP introspects the token, it gets the professional's identifier, name and role back. The
PDP uses the identifier for the consent check. See [Consent](#consent). The data holder records the
identifier, name and role in its audit log.

##### HinqBsnCredential

Every access token in this use case is bound to a single patient. The data user binds the token by
including a `HinqBsnCredential` in the access-token request. This credential carries the patient's
BSN. Its fields are listed in [HinqBsnCredential](credentials.html#hinqbsncredential).

When the PDP introspects the token at the data holder's Nuts node, it gets the BSN back. The PDP uses
it for the consent check and passes it on with the request.

**Why patient-bound tokens.** In Zorginzage, and by default in Nuts, an access token is bound to the
organization and the use case. The data holder derives the patient from each request. Nuts leaves this
choice to the use case. This use case deviates from Zorginzage and binds every token to one patient
for the following reasons:

- **Smaller impact of misuse.** An organization-level token can be used for any patient at the data
  holder. A leaked or misused patient-bound token exposes only one patient.
- **Trusted patient context.** The patient is part of the signed token, not of the unsigned HTTP
  request. A tampered token is rejected.
- **Every patient access passes the authorization server.** The data user needs a new token for each
  patient. This gives the data holder one place to apply rate limits, logging and alerting.
- **No request-body inspection.** The patient search is a POST request with the BSN in the body. The
  PDP does not read request bodies. The token gives the PDP the BSN for every request, including the
  patient search.

The `HinqBsnCredential` is self-attested. The data holder trusts the data user to provide the correct
BSN. The data holder still checks consent for this patient, data user and professional. See
[Consent](#consent). The rules for the data user are listed in [Conformance](#conformance).

#### Data Request

The access rules below govern the **data request** itself. The data holder evaluates them in its
policy decision point, or PDP. This specification does not prescribe how the PDP implements the
rules. It only requires that the PDP applies exactly these rules.

The access rules are:

- The access token **MUST** contain all information listed in [Consent](#consent).
- The access token **MUST** be a DPoP token. Every request **MUST** carry a valid DPoP proof for
  the access token, the HTTP method and the URL of the request. See
  [DPoP Proof](transactions.html#dpop-proof).
- Patient context is mandatory. The access token **MUST** be bound to a patient. The PDP takes the
  patient's BSN from the token, not from the request.
- The data holder **MUST** only return data of the patient the access token is bound to. A request
  that identifies another patient returns no data.
- Explicit patient consent **MUST** be checked before returning data. See [Consent](#consent).

**Why DPoP.** A Bearer token can be used by anyone who holds it. A DPoP token is bound to a key of
the data user's subject. A leaked token cannot be used without that key. Mutual TLS does not give
this protection, because the token is not bound to the client certificate.

#### Consent

Consent verification is part of the authorization decision. Before releasing data, the data holder
checks that the patient has given explicit consent for the requested exchange. Which consent registry
the data holder consults is an implementation detail. The data user does not need to know it.

The data holder needs the following information from the data user to perform the consent check. All
of it is carried in the credentials of the access-token request. The data user **MUST** provide all
of this information.

| Information | Source |
|-------------|--------|
| The BSN of the patient | The `HinqBsnCredential` |
| The URA of the requesting organization | The URA credential or the `X509Credential` |
| The Zorgaanbiedertype of the requesting organization | The Zorgaanbiedertype credential |
| The identifier of the healthcare professional | The `NutsEmployeeCredential` |

The data holder adds its own details to the consent check.

#### Audit Event Id

The data user and the data holder both log every access to patient data. The audit event id links
the audit events of both parties to the same action of the healthcare professional. With it, an
access can be traced from the data user's audit log to the data holder's audit log and back.

The data user sends the id in a `baggage` header, as defined in
[W3C Baggage](https://www.w3.org/TR/baggage/), with the key `audit.event.id`:

```text
baggage: audit.event.id=3f2c8a1e-6b4d-4e9a-9c1f-2a7d5e8b0c44
```

- Every FHIR request **MUST** carry the `baggage` header with an `audit.event.id`. The data holder
  rejects a request without it, or with an id that is not a version 4 UUID, with
  `400 Bad Request`.
- One id stands for one action of the healthcare professional, such as opening a patient. All FHIR
  requests of that action carry the same id. These are the data requests, their pages and the
  optional patient search.
- The id **MUST** be a randomly generated UUID. This is version 4 as defined in
  [RFC 9562](https://www.rfc-editor.org/rfc/rfc9562), in its text form. Other versions, such as
  version 1, contain a timestamp or a system identifier. That makes the id predictable, which could
  help an attacker cover their tracks in the audit logs.
- The id is the id of the matching event in the data user's own audit log.
- The data holder records the id with its own audit events of the request.

The token request does not carry the id. The token request goes to the data user's own Nuts node.

#### Conformance

The data holder **MUST** enforce the access rules described in [Data Request](#data-request).

The data holder **MUST** support the requests in the
[CapabilityStatement](CapabilityStatement-HINQIONDataHolder.html). The data user **MUST** only use
those requests and their search parameters, and the `next` links of paged results. See
[Paging](transactions.html#paging).

The data user:

- **MUST** include a `NutsEmployeeCredential` in the access-token request.
- **MUST** request a separate access token for every patient.
- **MUST** include a `HinqBsnCredential` with the patient's BSN in the access-token request.
- **MUST** provide all information listed in [Consent](#consent).
- **MUST** send an [audit event id](#audit-event-id) with every FHIR request.
- **MUST** only request data for a patient with whom the healthcare professional has a treatment
  relationship. The data holder does not verify the treatment relationship. The data user remains
  responsible for it.

### Network Security

In the production and acceptance environments, vendor organizations **MUST** use mutual TLS based on
PKIoverheid certificates for the FHIR requests. Mutual TLS means that both the server and the client
authenticate. HINQ's FHIR endpoint has a PKIoverheid G1 server certificate. HINQ accepts any client
certificate issued under G1 or G4. The environments are described in
[Environments](integration.html#environments).

The traffic between the Nuts nodes does not need mutual TLS. The Nuts endpoints use server
certificates from a publicly trusted CA.

The national specifications for network security, called "Veilig Netwerk", are not yet finalized.
The current concept version prescribes PKIoverheid certificates. These are already widely in use by
vendors.
