# JSON-LD Context for HINQ Credentials

`hinq-credentials-v1.jsonld` is the JSON-LD context that defines the HINQ credential types and
their fields. Its URL is not determined yet. `https://example.hinq.nl/credentials/v1` is a
**placeholder** URL. The same placeholder is used as the `hinq:` term namespace inside the file, so
replace both when the URL is known.

| Type | Fields |
|------|--------|
| `HinqUraCredential` | `credentialSubject.organization.ura` |
| `HinqAgbCredential` | `credentialSubject.organization.agb` |
| `HealthcareProviderRoleTypeCredential` | `credentialSubject.roleCodeNL` |
| `HinqBsnCredential` | `credentialSubject.bsn` |

The file follows the structure of the Nuts `NutsUraCredential` context. `organization` maps to
`schema:organization`, as in the Nuts contexts. The other fields map to the `hinq:` namespace.
Every term is protected, so a later context in a credential cannot redefine it. HINQ's Nuts node
refuses to issue a credential with a field that the context does not define.

The credentials are JWTs, so a change to the context does not break their signatures. It does change
the meaning of issued credentials. Publish a changed context under a new URL, such as `.../v2`.

## Who Uses It

Only HINQ. Its Nuts node uses the context to issue the `HinqUraCredential`, `HinqAgbCredential` and
`HealthcareProviderRoleTypeCredential`. The node loads it through
`jsonld.contexts.localmapping` or `jsonld.contexts.remoteallowlist`.

The data user's Nuts node does not need it. The HINQ credentials are JWTs, and the self-attested
`HinqBsnCredential` is protected by the signature of the JWT presentation. See
[JSON-LD Context](https://formelio.github.io/nl-hinq-ion-inzage-ig/credentials.html#json-ld-context)
in the Implementation Guide. How HINQ's node issues the credentials is described in
[`issuer/README.md`](../issuer/README.md).
