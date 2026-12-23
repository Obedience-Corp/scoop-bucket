# Obedience Corp Scoop bucket

[Scoop](https://scoop.sh) manifests for Obedience Corp tools on Windows.

```powershell
scoop install git
scoop bucket add obedience https://github.com/Obedience-Corp/scoop-bucket
scoop install obedience/festival
scoop install obedience/obey-voice
```

| Manifest | Tool | Published by |
|---|---|---|
| `festival.json` | [Festival](https://fest.build): `fest`, `festival` and `camp` | the Festival stable release workflow |
| `obey-voice.json` | [Obey Voice](https://github.com/Obedience-Corp/obey-voice), the terminal app | `just release create` in the Obey Voice repository |

Each manifest is written after its Windows archive is published and its checksum
verified. It is absent until the first such release. Do not edit one by hand.
