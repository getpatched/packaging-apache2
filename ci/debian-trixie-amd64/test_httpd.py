"""Run upstream core directive assertions on the packaged Debian server."""
from pathlib import Path
import subprocess
from types import SimpleNamespace

import pytest
from modules.core import test_012_config_off_t as upstream


@pytest.fixture(scope="session")
def server(tmp_path_factory):
    package, = Path("/build").glob("apache2-bin_*.deb")
    root = tmp_path_factory.mktemp("apache")
    subprocess.run(["dpkg-deb", "-x", package, root], check=True)
    return root


class DebianConfig(upstream.TestConfigOffT):
    def check_config(self, env, directive, value):
        conf = env / "httpd.conf"
        module = env / "usr/lib/apache2/modules/mod_mpm_event.so"
        conf.write_text(f'ServerRoot "{env}"\nServerName localhost\n'
                        f'LoadModule mpm_event_module "{module}"\n'
                        f'ErrorLog "{env}/error.log"\n{directive} {value}\n')
        result = subprocess.run([env / "usr/sbin/apache2", "-t", "-f", conf],
                                capture_output=True, text=True, timeout=10)
        return SimpleNamespace(exit_code=result.returncode, stderr=result.stderr)


def core_cases():
    for method in (upstream.TestConfigOffT.test_core_012_001,
                   upstream.TestConfigOffT.test_core_012_002,
                   upstream.TestConfigOffT.test_core_012_003):
        mark, = [m for m in method.pytestmark if m.name == "parametrize"]
        for case in mark.args[1]:
            if case.values[0] in {"LimitRequestBody", "LimitXMLRequestBody"}:
                yield method, *case.values


@pytest.mark.parametrize("method,directive,value", list(core_cases()))
def test_core_limits(server, method, directive, value):
    method(DebianConfig(), server, directive, value)
