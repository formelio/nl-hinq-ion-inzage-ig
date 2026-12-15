# Issuing the HINQ Credentials on the Nuts Node

This directory describes how HINQ's Nuts node issues and revokes the URA, AGB and Zorgaanbiedertype
Credentials. It is the implementation of the process on the
[Issuance & Lifecycle](https://formelio.github.io/nl-hinq-ion-inzage-ig/issuance.html) page. The
content of the credentials is specified on the
[Credentials](https://formelio.github.io/nl-hinq-ion-inzage-ig/credentials.html) page. Data users do
not need this directory.

The examples use the placeholders of the guide: the issuer DID `did:web:example.hinq.nl`, the
context URL `https://example.hinq.nl/credentials/v1` and the base URL `http://internal-nuts-base` of
the internal interface.

## Prerequisites

- **JSON-LD context.** The node checks at issuance that every field of a credential is defined in a
  context, also for a JWT credential. It must therefore load the HINQ context through
  `jsonld.contexts.localmapping` or `jsonld.contexts.remoteallowlist`. See
  [`jsonld/README.md`](../jsonld/README.md).
- **Status list.** The node publishes the StatusList2021 status lists on its public interface, under
  `/statuslist/`. The reverse proxy in front of the node must forward that path, because verifiers
  fetch the status list from it.
- **Signing key.** The node signs with the key of HINQ's `did:web` DID. That key is EC P-256, so the
  credentials are signed with `ES256`.

## Issue a Credential

Issue each credential with `POST /internal/vcr/v2/issuer/vc`, after the checks on the Issuance &
Lifecycle page have passed:

```bash
curl -X POST http://internal-nuts-base/internal/vcr/v2/issuer/vc \
  -H "Content-Type: application/json" \
  -d '{
    "@context": ["https://www.w3.org/2018/credentials/v1", "https://example.hinq.nl/credentials/v1"],
    "type": "HinqUraCredential",
    "issuer": "did:web:example.hinq.nl",
    "credentialSubject": {
      "id": "did:web:example.vendor.nl:iam:organization-a",
      "organization": { "ura": "12345678" }
    },
    "expirationDate": "2027-11-01T00:00:00Z",
    "format": "jwt_vc",
    "withStatusList2021Revocation": true
  }'
```

- `format` **MUST** be `jwt_vc`. The default is `ldp_vc`.
- `withStatusList2021Revocation` **MUST** be `true`. The node then adds the `credentialStatus`.
- `expirationDate` is one year after the issuance date.
- `credentialSubject.id` is the DID that the data user requested the credentials for.

The response is the credential as a JWT. HINQ delivers it to the data user.

The `HinqAgbCredential` and the `HealthcareProviderRoleTypeCredential` are issued the same way, with
their own `type` and `credentialSubject`. The `HealthcareProviderRoleTypeCredential` has
`roleCodeNL` directly in the `credentialSubject`.

## Revoke a Credential

Revoke a credential with `DELETE /internal/vcr/v2/issuer/vc/{id}`. The `id` is the `jti` of the
credential, URL-encoded:

```bash
curl -X DELETE \
  "http://internal-nuts-base/internal/vcr/v2/issuer/vc/$(jq -rn --arg id "<credential id>" '$id|@uri')"
```

The node sets the bit of the credential in its status list. A verifier that checks the status list
then rejects the credential.
