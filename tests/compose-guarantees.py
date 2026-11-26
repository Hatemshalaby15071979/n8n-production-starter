#!/usr/bin/env python3
"""Assert the compose guarantees that README.md and docs/STATUS.md claim.

Reads config that Compose has already rendered and normalised, as JSON, and
checks the properties themselves. Text patterns are deliberately not used:
Compose renders a port as a host_ip/target/published block and a capability
list as its own block, so grepping the rendered text misses both.
"""
import json
import pathlib
import sys

FAILURES = []


def load(path):
    with open(path, encoding="utf-8") as handle:
        return json.load(handle)


def check(number, description, condition, detail=""):
    if condition:
        print(f"OK    {number}. {description}")
    else:
        print(f"FAIL  {number}. {description}{(' — ' + detail) if detail else ''}")
        FAILURES.append(number)


def truthy(value):
    return str(value).strip().lower() in ("true", "1", "yes")


def main():
    main_cfg = load(sys.argv[1])
    ollama_cfg = load(sys.argv[2])

    services = main_cfg.get("services") or {}
    with_ollama = ollama_cfg.get("services") or {}
    n8n = services.get("n8n") or {}
    postgres = services.get("postgres") or {}
    networks = main_cfg.get("networks") or {}
    env = n8n.get("environment") or {}

    check(1, "compose defines the n8n and postgres services",
          {"n8n", "postgres"} <= set(services), f"saw {sorted(services)}")

    check(2, "ollama is opt-in behind its profile",
          "ollama" not in services and "ollama" in with_ollama)

    ports = n8n.get("ports") or []
    loopback = [p for p in ports
                if str(p.get("host_ip", "")) == "127.0.0.1" and str(p.get("target", "")) == "5678"]
    check(3, "n8n publishes 5678 on the loopback address only",
          len(ports) == 1 and len(loopback) == 1, f"saw {ports}")

    caps = [str(c).upper() for c in (n8n.get("cap_drop") or [])]
    check(4, "n8n drops every Linux capability", "ALL" in caps,
          f"saw cap_drop={n8n.get('cap_drop')}")

    security = " ".join(n8n.get("security_opt") or [])
    check(5, "n8n runs with no-new-privileges", "no-new-privileges" in security)
    check(6, "n8n is not privileged and cannot re-acquire privileges",
          not n8n.get("privileged") and not n8n.get("cap_add"),
          f"privileged={n8n.get('privileged')} cap_add={n8n.get('cap_add')}")

    mounts = json.dumps(n8n.get("volumes") or [])
    check(7, "n8n does not mount the Docker socket", "docker.sock" not in mounts)

    off_by_default = {
        "N8N_DIAGNOSTICS_ENABLED": "telemetry",
        "N8N_VERSION_NOTIFICATIONS_ENABLED": "version pings",
        "N8N_TEMPLATES_ENABLED": "the template gallery",
        "N8N_PERSONALIZATION_ENABLED": "personalisation",
        "N8N_HIRING_BANNER_ENABLED": "the hiring banner",
    }
    still_on = [name for name in off_by_default if truthy(env.get(name))]
    check(8, "telemetry, version pings, templates and personalisation are off",
          not still_on, f"still on: {sorted(still_on)}")

    check(9, "executions are pruned and age-limited",
          truthy(env.get("EXECUTIONS_DATA_PRUNE")) and str(env.get("EXECUTIONS_DATA_MAX_AGE", "")).isdigit())

    check(10, "nodes cannot read the environment or n8n's own files",
          truthy(env.get("N8N_BLOCK_ENV_ACCESS_IN_NODE"))
          and truthy(env.get("N8N_BLOCK_FILE_ACCESS_TO_N8N_FILES")))

    # The rendered config always resolves a variable from .env, so this one is
    # checked against the compose source: a secret must be required from the
    # environment, never written into the file.
    source = pathlib.Path(sys.argv[3]).read_text(encoding="utf-8")
    required = [name for name in ("POSTGRES_PASSWORD", "N8N_ENCRYPTION_KEY")
                if "${" + name + ":?" in source]
    check(11, "the database and encryption secrets are required from the environment",
          len(required) == 2, f"not required with ':?': {sorted({'POSTGRES_PASSWORD', 'N8N_ENCRYPTION_KEY'} - set(required))}")

    check(12, "postgres publishes no port", not (postgres.get("ports") or []),
          f"saw {postgres.get('ports')}")

    check(13, "the backend network is internal",
          (networks.get("backend") or {}).get("internal") is True)

    joined = sorted((postgres.get("networks") or {}).keys())
    check(14, "postgres joins the internal network only",
          joined == ["backend"], f"saw {joined}")

    check(15, "n8n reaches the database over the internal network",
          "backend" in (n8n.get("networks") or {}))

    for name, service in (("n8n", n8n), ("postgres", postgres)):
        check(16 if name == "n8n" else 17,
              f"{name} has a healthcheck and restarts itself",
              bool(service.get("healthcheck")) and service.get("restart") in
              ("unless-stopped", "always", "on-failure"),
              f"healthcheck={bool(service.get('healthcheck'))} restart={service.get('restart')}")

    ollama_services = with_ollama.get("ollama") or {}
    check(18, "ollama publishes no port",
          not (ollama_services.get("ports") or []), f"saw {ollama_services.get('ports')}")

    images = {name: service.get("image", "") for name, service in sorted(services.items())}
    print("NOTE  images in use: " + ", ".join(f"{n}={i}" for n, i in images.items()))
    floating = [name for name, image in images.items()
                if image.endswith(":latest") or ":" not in image.rsplit("/", 1)[-1]]
    check(19, "no image floats on the 'latest' tag, matching the README badge",
          not floating, f"floating: {floating}")

    total = 19
    if FAILURES:
        print(f"\n{len(FAILURES)} of {total} guarantees failed: {FAILURES}")
        return 1
    print(f"\nall {total} compose guarantees hold")
    return 0


if __name__ == "__main__":
    sys.exit(main())
