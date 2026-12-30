### Overview

This implementation guide describes how a data user retrieves **HINQ ION** data in a secure and
auditable way. HINQ ION is a gateway to the source systems of healthcare organizations. The data user
is a care provider with a treatment relationship with the patient.

In this pilot, the source system is **Medicom**, a huisartsinformatiesysteem. The data users are care
providers in the **Rivo-Noord** region, who use a Rivo-Noord viewer. The data is huisarts data. See
[Dataset](dataset.html).

In the longer term, this guide is meant to be a generic, reusable specification for making HINQ ION
data available. It is harmonized with two other generic Nuts specifications, Zorginzage and
360°-graden, and is largely derived from them.

### Status and Scope

This guide is a proposition for a production-grade pilot. A small, selected set of organizations
exchanges Medicom data with care providers in the Rivo-Noord region. The guide reuses the building
blocks that exist today, and its choices are made for this pilot. That is why its version is below
1.0.

The current version is 0.4.0. [History](changes.html) lists the changes per version.

> **Versioning rule.** Several choices are deliberate simplifications for a small pilot. They are
> expected to change when the scope grows. For example, the endpoints are configured instead of
> discovered. HINQ issues the organization credentials instead of a national authority. A new version
> follows when the pilot grows beyond a handful of organizations. A new version also follows when a
> national URA issuer becomes available.

### Relationship to the Zorginzage Specification

This guide reuses technical building blocks from the
[Zorginzage 2026 template](https://nuts-foundation.github.io/nl-zorginzage-ig/). It copies the
relevant content, so it does not change when Zorginzage changes. The Zorginzage chapters on
governance, reciprocity, commitment, roadmap and release policy are out of scope.

This guide deviates from Zorginzage on these points:

- **Addressing is out of scope.** The data user knows the data holder's endpoints up front. See
  [Addressing](exchange.html#addressing).
- **Only gericht bevragen.** There is a single known data holder. See
  [Exchange Pattern](exchange.html#exchange-pattern-gericht-bevragen).
- **HINQ-issued organization credentials.** HINQ issues the URA and Zorgaanbiedertype
  Credentials. The data user can present an `X509Credential` from a UZI server certificate instead
  of the URA Credential. See [Healthcare Organization](exchange.html#healthcare-organization) and
  [Issuance & Lifecycle](issuance.html).
- **Patient-bound access tokens.** In Zorginzage, an access token is bound to one organization. In
  this guide, it is also bound to one patient. See
  [BsnCredential](exchange.html#bsncredential).

### Key Technical Choices

- **Nuts v6.** Organizations authenticate with did:web and Verifiable Credentials. The data user gets
  an access token for the `ion_inzage` scope from HINQ's Nuts node. See
  [Access Control](exchange.html#access-control).
- **DPoP tokens.** Every access token is bound to a key of the data user. The data user sends a new
  DPoP proof with every request. See
  [DPoP Proof](transactions.html#dpop-proof).
- **Consent.** The data holder checks the patient's consent at every request. See
  [Consent](exchange.html#consent).
- **FHIR R4.** The data user requests the patient's data per resource type. The
  [CapabilityStatement](CapabilityStatement-HINQIONDataHolder.html) lists the allowed requests.
- **Audit event id.** Every FHIR request carries an audit event id in a `baggage` header. It links
  the audit logs of the data user and the data holder. See
  [Audit Event Id](exchange.html#audit-event-id).
- **Mutual TLS.** The FHIR requests use mutual TLS with PKIoverheid certificates. See
  [Network Security](exchange.html#network-security).

### Participating Parties and Roles

The use case has two roles:

- **Data holder.** Vastleggen / beschikbaarstellen, which means record and make available. HINQ ION
  makes the data of the source systems available to a data user, after authentication and
  authorization.
- **Data user.** Raadplegen / tonen, which means consult and display. The data user requests the
  data from HINQ ION and displays it to the healthcare professional. The data user is always the
  organization, not the healthcare professional. In this pilot, the data user is a care provider in
  the Rivo-Noord region that uses a Rivo-Noord viewer.

A participant does not have to implement both roles. There is no mandatory reciprocity.

Behind HINQ ION are the **source organizations**. These are the healthcare organizations whose source
systems store the data. HINQ ION does not store the data itself. At every request, it retrieves the
data from the source system on behalf of the source organization. Every source organization has its
own Nuts identity at HINQ ION. The data user only exchanges with HINQ ION. HINQ ION handles the
authorization towards the source systems.

| Party | Data holder | Data user |
|-------|:--:|:--:|
| HINQ ION, gateway to the Medicom source systems | ✓ |   |
| Care providers in the Rivo-Noord region, through a Rivo-Noord viewer | | ✓ |

HINQ is the owner of this specification and the trusted issuer of the organization credentials.

### Organization of This Guide

- [Exchange Architecture](exchange.html): the rules for addressing, authentication, access control,
  consent, audit logging and network security.
- [Credentials](credentials.html): the type, fields, meaning and format of every credential.
- [Issuance & Lifecycle](issuance.html): how HINQ checks, issues, renews and revokes the organization
  credentials.
- [Transactions](transactions.html): the sequence diagram, and an example of every request and
  response.
- [Integration](integration.html): the steps a data user follows to connect, with configuration and
  test requests.
- [Dataset](dataset.html): the huisarts data, and the request for each data element.
- [Artifacts](artifacts.html): the
  [CapabilityStatement](CapabilityStatement-HINQIONDataHolder.html) and an example Patient. The
  CapabilityStatement is the machine-readable list of the supported requests.
- [History](changes.html): the changes per version.

### Support

For help with this specification, join the
[Nuts Foundation Slack](https://join.slack.com/t/nuts-foundation/shared_invite/zt-420yjjig5-FpyD6enK0egq2ZO5WJh6vQ).
