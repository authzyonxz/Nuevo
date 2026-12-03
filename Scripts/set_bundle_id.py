#!/usr/bin/env python3
"""Troca a identidade do app entre as duas receitas suportadas.

Por que existe: o backend depende da assinatura.

  iOS 26.0–26.6.1  -> bad_query + MHA-C2
      Assinatura: com.apple.mobile.MobileHouseArrest (enterprise + wildcard).
      App Group NAO e necessario (e wildcard nao carrega o entitlement).

  iOS 26.7+ / 27.x -> worse_query
      Assinatura: bundle id proprio + App Group.
      Profile precisa carregar App Groups (AltStore/SideStore/Sideloadly com
      Apple ID, ou App ID explicito com a capability). Bundle id com.apple.*
      impede o signer de criar o grupo — foi o que o 3105-lite reverteu.

Uso:
    python Scripts/set_bundle_id.py --own com.external.app
    python Scripts/set_bundle_id.py --own com.external.app --group group.com.external.app
    python Scripts/set_bundle_id.py --mha
"""
import argparse
import plistlib
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
INFO = ROOT / "Resources" / "Info.plist"
ENTITLEMENTS = ROOT / "Resources" / "FFPatch.entitlements"
MHA_ID = "com.apple.mobile.MobileHouseArrest"
DEFAULT_GROUP = "group.com.external.app"


def write_entitlements(payload):
    data = {key: value for key, value in payload.items() if value not in ("", None)}
    ENTITLEMENTS.write_bytes(plistlib.dumps(data))


def apply(bundle_id, entitlements, note):
    with INFO.open("rb") as handle:
        info = plistlib.load(handle)
    info["CFBundleIdentifier"] = bundle_id
    with INFO.open("wb") as handle:
        plistlib.dump(info, handle, fmt=plistlib.FMT_XML)
    write_entitlements(entitlements)

    print(f"OK  bundle id -> {bundle_id}")
    print(f"    entitlements -> {ENTITLEMENTS.name}: {list(entitlements) or '(vazio)'}")
    print("")
    for line in note:
        print(f"    {line}")


def main() -> int:
    parser = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument("--mha", action="store_true",
                       help="iOS 26.0-26.6.1: com.apple.mobile.MobileHouseArrest (bad_query/MHA-C2)")
    group.add_argument("--own", metavar="BUNDLE_ID",
                       help="iOS 26.7+/27.x: proprio bundle id + App Group (worse_query)")
    parser.add_argument("--group", metavar="GROUP_ID", default=DEFAULT_GROUP,
                        help=f"App Group do profile (padrao {DEFAULT_GROUP})")
    args = parser.parse_args()

    if args.mha:
        apply(MHA_ID, {}, [
            "Assine com certificado ENTERPRISE + profile WILDCARD.",
            "AltStore/SideStore/Sideloadly nao suportam esse caminho.",
            "Em iOS 26.7+/27.x esta build NAO funciona no worse_query (sem App Group real).",
        ])
        return 0

    bundle_id = args.own.strip()
    if "." not in bundle_id:
        print("erro: bundle id invalido", file=sys.stderr)
        return 1
    group_id = args.group.strip() or DEFAULT_GROUP
    if not group_id.startswith("group."):
        print("erro: App Group deve comecar com 'group.'", file=sys.stderr)
        return 1

    apply(bundle_id, {"com.apple.security.application-groups": [group_id]}, [
        f"Assine com um profile que carregue o App Group {group_id}.",
        "AltStore/SideStore/Sideloadly com Apple ID criam o grupo automaticamente.",
        "O signer reescreve o valor do entitlement para o grupo real do profile.",
        "A API usa package fixo 'external1' — trocar o bundle id nao quebra o login;",
        "so a Keychain muda de namespace (re-login necessario).",
    ])
    return 0


if __name__ == "__main__":
    sys.exit(main())
