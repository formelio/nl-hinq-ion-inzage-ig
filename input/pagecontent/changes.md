### Version: 0.4.0 (Current)

- [Implementation Guide](https://formelio.github.io/nl-hinq-ion-inzage-ig/)
- [Compare to v0.3.0](https://github.com/formelio/nl-hinq-ion-inzage-ig/compare/v0.3.0...main)

Significant changes:

- **HINQ ION as a gateway.** HINQ ION is a gateway to the source systems and does not store the data
  itself. Every source organization has its own Nuts identity at HINQ ION. See
  [Participating Parties and Roles](index.html#participating-parties-and-roles).
- **Layers separated.** Credentials & Issuance is split into [Credentials](credentials.html) and
  [Issuance & Lifecycle](issuance.html). Nuts API calls and node configuration are now only in
  [Integration](integration.html) for the data user, and in `issuer/README.md` in the repository for
  HINQ.
- **Credential roles.** "Signing party" is now issuer and "trusted party" is now trust anchor. A third
  role, the authentic source, is new. See [Credential Overview](credentials.html#credential-overview).
- **Random audit event id.** The audit event id must be a version 4 UUID. The data holder rejects any
  other id with `400`. See [Audit Event Id](exchange.html#audit-event-id).
- **JWT credentials.** HINQ issues the URA and Zorgaanbiedertype credentials as JWTs, signed
  with `ES256`. The data user's Nuts node no longer needs the HINQ JSON-LD context, so the JSON-LD
  configuration is removed from Integration. The presentation definition accepts `jwt_vc` with
  `ES256` next to `PS256`.
- **Standard organization type credential.** The Zorgaanbiedertype Credential now has the type
  `HealthcareProviderRoleTypeCredential` of the Nuts credential catalog, instead of
  `HinqHealthcareProviderRoleTypeCredential`. Its content is unchanged. HINQ remains the issuer, and
  revocation stays StatusList2021.
- **`Hinq` prefix removed.** `HinqUraCredential` and `HinqBsnCredential` are renamed to
  `UraCredential` and `BsnCredential`. Their content is unchanged. The HINQ JSON-LD context and both
  policy files use the new names.
- **Organization type verified at Vektis.** HINQ checks the requested Zorgaanbiedertype against
  Vektis. Before, HINQ only checked that the code exists in the OrganisatieTypeCodelijst. See
  [Checks](issuance.html#checks).
- **AGB removed.** The AGB Credential, `HinqAgbCredential`, is removed, and the data holder no
  longer uses the AGB. The access decision does not need it. The `X509Credential` is now an
  alternative to the URA Credential only. Before, it replaced the URA and AGB Credentials. The HINQ
  JSON-LD context and the presentation definition in both policy files are changed to match.
- **Requests from a known contact person.** HINQ only accepts a credential request from a known
  contact person of the organization. HINQ does not verify that the organization controls the DID. See
  [Checks](issuance.html#checks).
- **Contract required.** HINQ only issues credentials to an organization that is covered by a contract
  for this use case. See [Contract](issuance.html#contract).
- **No `429` status code.** The Errors section no longer lists `429 Too Many Requests`. When the
  data holder would return it also depends on the source systems, and is not determined yet. A
  later version can add it when it is needed.
- **Error responses.** Not every error response has an `OperationOutcome`. A `401` for an invalid DPoP
  proof has the error `invalid_dpop_proof`. An unexpected error at the data holder returns `500`. See
  [Errors](transactions.html#errors).
- **Authorization server per source organization.** Every source organization has its own
  authorization server. Before, the guide listed one for HINQ ION. See
  [Addressing](exchange.html#addressing).
- **Real endpoints.** The guide now has the real FHIR base URLs and the real host names of the
  authorization servers, for acceptance and production. See
  [Connection Details](integration.html#connection-details).
- **Employee number.** The healthcare professional is identified by employee number. See
  [Healthcare Professional](exchange.html#healthcare-professional).
- **Issuer DID for acceptance.** The guide and the acceptance policy file now have HINQ's real issuer
  DID for acceptance. See [Credential Specifications](credentials.html#credential-specifications).
- **JSON-LD context URL.** The context has the final URL `https://hinq.nl/credentials/v1`. HINQ does
  not host the context. See [JSON-LD Context](credentials.html#json-ld-context).
- **Policy files work with Nuts node v6.2.** The node now starts with the policy files, accepts the
  HINQ-issued credentials and returns the full DID in the claim `organization_id`. See the
  [policy files](https://github.com/formelio/nl-hinq-ion-inzage-ig/tree/main/policy).
- **Clearer text.** The text of all pages is shorter and repeats less. The rules are unchanged.
  The data user is now always the care provider as an organization. It is not the viewer or the
  healthcare professional.

### Version: 0.3.0

- [Implementation Guide](https://formelio.github.io/nl-hinq-ion-inzage-ig/)
- [Compare to v0.2.0](https://github.com/formelio/nl-hinq-ion-inzage-ig/compare/v0.2.0...v0.3.0)

Significant changes:

- **Audit event id.** Every FHIR request carries a `baggage` header with an `audit.event.id`. It
  links the audit events of the data user and the data holder for one action of the healthcare
  professional. The id is a UUID. A request without a valid id gets `400`.
- **Data requests scoped by the token.** The data holder takes the patient from the access token. A
  data request no longer needs `patient={id}`, for example `GET {fhir_base}/Observation`. The
  `patient` parameter is optional. An id of another patient than the token's returns an empty
  Bundle. The same applies to a patient search for another BSN. The patient search on BSN is
  optional and only needed to retrieve the `Patient` resource.
- **Read requests not supported.** The guide states explicitly that read requests on a single
  resource are not supported. References between resources are resolved with the searches of the
  Dataset and their `_include`s. A read request gets `400`.

### Version: 0.2.0

- [Implementation Guide](https://formelio.github.io/nl-hinq-ion-inzage-ig/)
- [Compare to v0.1.0](https://github.com/formelio/nl-hinq-ion-inzage-ig/compare/v0.1.0...v0.2.0)

Significant changes:

**Changes for implementers**

- **Patient-bound access tokens.** Every access token is bound to one patient through the
  self-attested `HinqBsnCredential`. The data user requests a separate token for every patient.
- **DPoP access tokens.** The access token is a DPoP token. The data user sends a new DPoP proof
  with every FHIR request, and the data holder validates it.
- **X509Credential as an alternative.** An `X509Credential` from a UZI server certificate is
  accepted instead of the URA and AGB credentials. The Zorgaanbiedertype credential is always
  required.
- **Credential types renamed.** `UraCredential`, `AgbCredential` and
  `HealthcareProviderRoleTypeCredential` are renamed to `HinqUraCredential`, `HinqAgbCredential`
  and `HinqHealthcareProviderRoleTypeCredential`.
- **Network security clarified.** Mutual TLS applies to the FHIR requests only. HINQ's FHIR
  endpoint has a PKIoverheid G1 server certificate and accepts G1 or G4 client certificates. The
  Nuts endpoints use publicly trusted certificates.
- **CapabilityStatement completed.** The CapabilityStatement lists every allowed request of the
  dataset, with the required and optional search parameters. Other search parameters are not
  allowed. The `subject` parameter is no longer accepted as an alternative to `patient`.
- **Paging and errors.** The data holder may return paged results with `next` links. The Errors
  section adds `429`, `502`, `503` and `504`, with retry guidance. A request for a resource type that
  the CapabilityStatement does not list returns `400`.
- **Medication agreements.** The data element "Current medication" is renamed to "Medication
  agreements", because the request returns current and past agreements.
- **Treatment relationship.** The data user is responsible for only requesting data for patients
  with whom the professional has a treatment relationship.
- **Consent information.** The professional's role is no longer part of the consent check. It is
  recorded for audit logging.

**Pages**

- **Exchange Architecture restructured.** The page has an exchange flow overview, a short
  Addressing section, and an Access Control section that covers the token request, the data
  request, consent and conformance. The Consent section lists the information the data user must
  provide, without naming a consent registry.
- **Credentials & Issuance rewritten.** The page covers the credential overview with the signing
  and trusted party, the credential specifications, the self-attested credentials, the JSON-LD
  context, issuance and the lifecycle.
- **Transactions restructured.** The page has an updated sequence diagram and examples for the
  access token request, the DPoP proof, token introspection, patient search, data request and
  errors.
- **Integration page added.** The new page describes the steps a data user follows to connect: the
  Nuts node configuration, the organization subject, the credentials, mTLS for the FHIR requests
  and test requests with DPoP proofs.
- **Dataset defined.** The Dataset page lists the huisarts data elements and a generic request for
  each. Medicom provides STU3 resources following MedMij Huisartsgegevens 2.0. The HINQ ION service
  converts them to R4.
- **Use Case & Roles removed.** The Dutch page repeated the Home page. Its role definitions and the
  owner and trusted issuer are now on the Home page.
- **Deviations from Zorginzage.** The list of deviations on the Home page is complete.
- **History page renamed.** The changelog moved from `history.html` to `changes.html`, because the
  publication process reserves `history.html` for the list of published versions.

**Repository**

- **Policy rewritten.** The Nuts policy is split into a production and an acceptance file. It now
  covers the `X509Credential`, the `NutsEmployeeCredential` and the `HinqBsnCredential`, and uses
  the valid `scope_policy` value `profile-only`.
- **JSON-LD context added.** The repository contains the JSON-LD context for the HINQ credential
  types.
- **Spelling.** The guide uses American English.

### Version: 0.1.0

- [Implementation Guide](https://formelio.github.io/nl-hinq-ion-inzage-ig/)
- [Source code](https://github.com/formelio/nl-hinq-ion-inzage-ig)

Initial proposition for the HINQ ION Inzage pilot: making HINQ ION (Medicom) data available to the
Rivo-Noord region viewers for a select set of organizations. Reuses the Zorginzage 2026 building
blocks (copied in, not referenced) and drops the Zorginzage governance, roadmap and release-policy
chapters. Key pilot deviations: addressing is out of scope (endpoints are hardcoded), exchange is
always gericht bevragen, and organization credentials (URA, AGB and Zorgaanbiedertype) are issued by
HINQ.

<!-- Template for future entries:
### Version: 0.5.0
- [Compare to v0.4.0](https://github.com/formelio/nl-hinq-ion-inzage-ig/compare/v0.4.0...main)
- Significant changes:
-->
