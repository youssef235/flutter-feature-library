"""One-off restructure of the store-catalog feature into domain/data/presentation."""
import os, re, pathlib

root = pathlib.Path('/home/sandbox/work/banna-web-spike/src/features/store-catalog')
os.makedirs(root / 'domain', exist_ok=True)
os.makedirs(root / 'data', exist_ok=True)
os.makedirs(root / 'presentation', exist_ok=True)

# move files
moves = {
    'format.ts': 'domain/format.ts',
    'model.ts': 'data/model.ts',
    'api.ts': 'data/store-catalog-api.ts',
}
for src, dst in moves.items():
    os.replace(root / src, root / dst)

for name in os.listdir(root / 'ui'):
    os.replace(root / 'ui' / name, root / 'presentation' / name)
os.rmdir(root / 'ui')

# split the domain entities out of the data model
model = (root / 'data/model.ts').read_text()
start = model.index('export type Product')
end = model.index('const text =')
entities = model[start:end]
domain = (
    "/**\n"
    " * The store catalogue as the rest of the system speaks about it: plain\n"
    " * data, no transport, no framework. Any layer may import this file.\n"
    " */\n\n"
    + entities
)
(root / 'domain/product.ts').write_text(domain)

# the data layer keeps the parsing and re-exports the entities it produces
parsing = model[:start] + model[end:]
parsing = parsing.replace(
    "import type { Category, Product, StoreHome } from './model';", ''
)
parsing = (
    "/**\n"
    " * The wire shapes of `/api/v1/store/*` and the parsing that turns them into\n"
    " * domain entities. Nothing outside the data layer parses API JSON.\n"
    " */\n\n"
    "import type { Category, Product, StoreHome } from '../domain/product';\n\n"
    + parsing.split('\n', 1)[1]
)
(root / 'data/model.ts').write_text(parsing)

# import rewrites
def rewrite(path, pairs):
    p = root / path
    text = p.read_text()
    for old, new in pairs:
        text = text.replace(old, new)
    p.write_text(text)

rewrite('presentation/ProductRow.tsx', [("from '../format'", "from '../domain/format'"), ("from '../model'", "from '../domain/product'")])
rewrite('presentation/ProductDetail.tsx', [("from '../format'", "from '../domain/format'"), ("from '../model'", "from '../domain/product'")])
rewrite('presentation/ProductSpecs.tsx', [("from '../format'", "from '../domain/format'"), ("from '../model'", "from '../domain/product'")])
rewrite('presentation/ProductBuyBar.tsx', [("from '../format'", "from '../domain/format'")])
rewrite('presentation/StoreIndex.tsx', [("from '../model'", "from '../domain/product'"), ("from '../format'", "from '../domain/format'")])
rewrite('presentation/useLiveProduct.ts', [("from '../model'", "from '../domain/product'")])
rewrite('data/store-catalog-api.ts', [("from './model'", "from './model'"), ("from '@/lib/http'", "from '@/lib/http'")])
rewrite('presentation/LoadMeasurement.tsx', [])
print('restructured')
