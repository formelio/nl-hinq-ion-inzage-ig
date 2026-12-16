This page describes the issuance governance of the organization credentials that HINQ issues: the
URA and Zorgaanbiedertype Credentials. It covers why HINQ is the issuer, what HINQ checks before
it issues a credential, and how the credentials are kept up to date. It does not apply to the
`X509Credential` or to the self-attested credentials.

- The format and meaning of the credentials are described in [Credentials](credentials.html).
- How a data user loads the credentials into its Nuts node is described in
  [Integration](integration.html#step-4-load-the-credentials-into-the-wallet).

### Why HINQ Acts as Issuer

There is no authoritative national issuer for these credentials today. The URA can be derived from a
UZI server certificate, but every vendor then has to obtain and manage its own certificate. For the
Zorgaanbiedertype, there is no issuer at all. HINQ therefore performs the checks and issues the
credentials for the pilot. As a non-profit care cooperation, it already performs these checks for
several hundred organizations across various care sectors.

The role is handed over once an authoritative alternative exists. Each credential is kept separate,
so the switch can be made per credential.

### Contract

Issuance is backed by contracts. The region has signed contracts for this use case. Before HINQ
issues credentials to an organization, it checks that a contract covers that organization. An
organization without a contract does not get the credentials, so it cannot obtain an access token.

### Requesting Credentials

Issuance in this pilot is a deliberately simple, manual process. It stays that way while no
automated, authoritative issuer exists.

1. The data user sends HINQ the URA and the organization type of the organization,
   and the **DID** it requests the credentials for. How to send them is described in
   [Obtain the Organization Credentials](integration.html#step-3-obtain-the-organization-credentials).
2. HINQ checks that a [contract](#contract) covers the organization, and checks the details
   against the authentic sources. See [Checks](#checks).
3. HINQ issues the credentials to that DID, as specified in
   [Credential Specifications](credentials.html#credential-specifications).
4. HINQ delivers the credentials to the data user, for example by e-mail.

### Checks

HINQ checks every detail against its authentic source before it issues a credential. The authentic
sources are also listed in [Credential Overview](credentials.html#credential-overview).

| Credential | Authentic source | Check |
|------------|------------------|-------|
| URA Credential | UZI register | The organization exists under this URA. |
| Zorgaanbiedertype Credential | Vektis | The requested Zorgaanbiedertype is the organization type that Vektis derives from the zorgsoort of the organization with this URA. |

HINQ does not issue the Zorgaanbiedertype Credential when the value differs, or when no value is
known for the organization.

An organization that uses an `X509Credential` still sends its URA. HINQ needs the URA to check the
Zorgaanbiedertype.

HINQ only accepts a request from a known contact person of the organization. This confirms that the
request comes from the organization. HINQ relies on this contact person for the DID, but does not
verify that the organization controls the DID. A swapped or mistyped DID is therefore a risk. In this
pilot the risk is limited, because there are a few known organizations. At a larger scale, a
stronger proof of DID ownership is needed, for example a request signed with the key of the DID.

### Responsibility

The checks of HINQ reduce the risk of incorrect credentials, but they do not shift the
responsibility. The data user's organization **is responsible** for the correctness of the details
it provides to HINQ. These are the URA, the organization type and the DID.

### Lifecycle

#### Validity and Renewal

Each credential is **valid for one year**. This matches the maturity of this pilot. When the
validation rules change, the whole network has adopted the change within at most a year. That is the
remaining lifetime of the longest-running credential.

Credentials are **rechecked and re-issued every year**. HINQ re-runs the [Checks](#checks) before it
issues a fresh credential. Expiry and re-issuance are deliberately aligned. The yearly renewal also
confirms that the organization still exists in its current form. The data user replaces the old
credentials with the new ones before the old ones expire.

#### Changes and Revocation

HINQ revokes a credential by marking it as revoked in the status list that the `credentialStatus`
of the credential points to. A revoked credential no longer passes verification and can no longer be
used to obtain an access token.

A yearly recheck cannot catch every change in time. The **data user is therefore responsible for
reporting changes to HINQ**. Examples are:

- The organization ceases to exist.
- The organization merges with or is acquired by another organization.
- The URA or the organization type changes.

On such a report, HINQ revokes the affected credentials. Where applicable, it issues new ones.

Where the pilot governance requires a credential to be revoked, HINQ revokes it on a formal request.
