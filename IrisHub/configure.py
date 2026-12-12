import os, json, pathlib, re
cfg=json.loads(pathlib.Path('build-system/appstore-configuration.json').read_text())
i,h=os.environ['TG_API_ID'].strip(),os.environ['TG_API_HASH'].strip()
if not i.isdecimal() or not re.fullmatch('[0-9a-fA-F]{32}',h):
    raise SystemExit('Set TG_API_ID and TG_API_HASH repository secrets and rerun')
cfg.update(api_id=i,api_hash=h,is_appstore_build='false',sg_config='')
pathlib.Path('iris.json').write_text(json.dumps(cfg))
