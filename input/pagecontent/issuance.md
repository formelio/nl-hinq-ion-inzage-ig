This page describes how HINQ issues the URA and Zorgaanbiedertype Credentials and keeps them up to
date. The `X509Credential` and the self-attested credentials have no issuance process at HINQ.

- [Credentials](credentials.html) describes the format and meaning of the credentials.
- [Integration](integration.html#step-4-load-the-credentials-into-the-wallet) describes how a data
  user loads the credentials into its Nuts node.

### Why HINQ Acts as Issuer

There is no authoritative national issuer for these credentials today. The URA can be derived from a
UZI server certificate, but every vendor then has to obtain and manage its own certificate. For the
Zorgaanbiedertype, there is no issuer at all. HINQ therefore performs the checks and issues the
credentials for the pilot. As a non-profit care cooperation, it already performs these checks for
several hundred organizations across various care sectors.

HINQ hands over this role when an authoritative alternative exists. The credentials are separate, so
the switch can be made per credential.

### Contract

HINQ only issues credentials to an organization that is covered by a contract for this use case. The
region has signed these contracts. An organization without a contract does not get the credentials,
so it cannot get an access token.

### Requesting Credentials

Issuance is a deliberately simple, manual process. It stays manual while no automated, authoritative
issuer exists.

1. The data user sends HINQ the URA, the organization type and the **DID** of its organization. See
   [Obtain the Organization Credentials](integration.html#step-3-obtain-the-organization-credentials).
2. HINQ checks that a [contract](#contract) covers the organization, and checks the details
   against the authentic sources. See [Checks](#checks).
3. HINQ issues the credentials to that DID, as specified in
   [Credential Specifications](credentials.html#credential-specifications).
4. HINQ delivers the credentials to the data user, for example by e-mail.

### Checks

HINQ checks the URA and the organization type against their
[authentic source](credentials.html#credential-overview) before it issues a credential.

| Credential | Authentic source | Check |
|------------|------------------|-------|
| URA Credential | UZI register | The organization exists under this URA. |
| Zorgaanbiedertype Credential | Vektis | The requested Zorgaanbiedertype is the organization type that Vektis derives from the zorgsoort of the organization with this URA. |

HINQ does not issue the Zorgaanbiedertype Credential when the value differs, or when no value is
known for the organization.

An organization that uses an `X509Credential` still sends its URA. HINQ needs the URA to check the
Zorgaanbiedertype.

HINQ only accepts a request from a known contact person of the organization. This confirms that the
request comes from the organization.

**Accepted risk.** HINQ relies on the contact person for the DID. It does not verify that the
organization controls the DID, so a swapped or mistyped DID is a risk. The risk is limited in this
pilot, because there are a few known organizations. A larger scale needs a stronger proof of DID
ownership, for example a request signed with the key of the DID.

### Responsibility

The data user's organization **is responsible** for the correctness of the URA, the organization type
and the DID that it provides to HINQ. The checks of HINQ reduce the risk of incorrect credentials,
but they do not shift this responsibility.

### Lifecycle

#### Validity and Renewal

Each credential is **valid for one year**. This matches the maturity of this pilot. When the
validation rules change, all credentials follow the new rules within a year.

HINQ **rechecks and re-issues the credentials every year**. It repeats the [Checks](#checks) before it
issues a new credential. This also confirms that the organization still exists in its current form.
The data user replaces the old credentials before they expire.

#### Changes and Revocation

A yearly recheck cannot catch every change in time. The **data user is therefore responsible for
reporting changes to HINQ**. Examples are:

- The organization ceases to exist.
- The organization merges with or is acquired by another organization.
- The URA or the organization type changes.

After such a report, HINQ revokes the affected credentials. Where applicable, it issues new ones.
HINQ also revokes a credential on a formal request when the pilot governance requires it.

HINQ revokes a credential by marking it as revoked in the status list that its `credentialStatus`
points to. A revoked credential no longer passes verification, so the data user cannot get an access
token with it.
