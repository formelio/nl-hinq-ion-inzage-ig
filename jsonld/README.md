# JSON-LD Context for HINQ Credentials

`hinq-credentials-v1.jsonld` is the JSON-LD context that defines the HINQ credential types and
their fields. Its URL is `https://hinq.nl/credentials/v1`. The URL is only a name. HINQ does not host
the file there. The same URL is the `hinq:` term namespace inside the file.

| Type | Fields |
|------|--------|
| `UraCredential` | `credentialSubject.organization.ura` |
| `HealthcareProviderRoleTypeCredential` | `credentialSubject.roleCodeNL` |
| `BsnCredential` | `credentialSubject.bsn` |

The file follows the structure of the Nuts `NutsUraCredential` context. `organization` maps to
`schema:organization`, as in the Nuts contexts. The other fields map to the `hinq:` namespace.
Every term is protected, so a later context in a credential cannot redefine it. Nuts node v6.2 does
not check the fields of a JWT credential against the context. Check the field names before issuing a
credential.

The credentials are JWTs, so a change to the context does not break their signatures. It does change
the meaning of issued credentials. Give a changed context a new URL, such as `.../v2`.

## Who Uses It

Only HINQ. Its Nuts node uses the context to issue the `UraCredential` and
`HealthcareProviderRoleTypeCredential`. The node loads it from a local
file through `jsonld.contexts.localmapping`.

The data user's Nuts node does not need it. The HINQ credentials are JWTs, and the self-attested
`BsnCredential` is protected by the signature of the JWT presentation. See
[JSON-LD Context](https://formelio.github.io/nl-hinq-ion-inzage-ig/credentials.html#json-ld-context)
in the Implementation Guide. How HINQ's node issues the credentials is described in
[`issuer/README.md`](../issuer/README.md).
