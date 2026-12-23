#!/usr/bin/env bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

# PGO v6 dropped the helm chart; upstream installs via kustomize
# (config/default + examples/postgrescluster) from the release tag tarball.
rm -rf config examples images
curl -fsSL "https://github.com/CrunchyData/postgres-operator/archive/refs/tags/${VERSION}.tar.gz" -o /tmp/postgres-operator.tgz
mkdir -p /tmp/postgres-operator-src
tar -xzf /tmp/postgres-operator.tgz -C /tmp/postgres-operator-src --strip-components=1
cp -r /tmp/postgres-operator-src/config /tmp/postgres-operator-src/examples .
# Embed the essential related images (operator, newest Postgres, pgBackRest,
# PgBouncer, exporter, pgAdmin, upgrade) parsed from images-by-tag; the full
# matrix (every Postgres/PostGIS variant) is too large to embed.
mkdir -p images/shim
python3 - <<'PY'
import re
text = open('config/components/images-by-tag/kustomization.yaml').read()
pairs = re.findall(r'- name: (\S+)\n\s+newName: (\S+)\n\s+newTag: (\S+)', text)
images = {name: f'{repo}:{tag}' for name, repo, tag in pairs}
selected = []
# operator image for this release line (image-postgres-operator-<major.minor>)
ops = sorted(n for n in images if n.startswith('image-postgres-operator-'))
selected.append(images[ops[-1]])
# newest plain Postgres image (image-crunchy-postgres-<major>, no -gis-)
pgs = sorted((int(n.rsplit('-', 1)[1]), n) for n in images
             if re.fullmatch(r'image-crunchy-postgres-\d+', n))
selected.append(images[pgs[-1][1]])
for name in ('image-pgbackrest', 'image-pgbouncer', 'image-postgres-exporter',
             'image-pgadmin', 'image-crunchy-upgrade'):
    if name in images:
        selected.append(images[name])
open('images/shim/crunchyImages', 'w').write('\n'.join(selected) + '\n')
print('\n'.join(selected))
PY
echo "init success, next run sealos build"
