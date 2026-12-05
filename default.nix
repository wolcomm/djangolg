final: prev:
let
  pythonOverlay =
    pythonFinal: pythonPrev:
    let
      inherit (pythonFinal) buildPythonPackage;
    in
    {
      djangolg = buildPythonPackage rec {
        pname = "djangolg";
        version = "0.2.3.dev1";
        src = ./.;
        pyproject = true;
        build-system = with pythonFinal; [ setuptools ];
        dependencies = with pythonFinal; [
          requests
          napalm
          setuptools
        ];
        nativeCheckInputs = with pythonFinal; [
          django
          pytestCheckHook
          pytest-django
          pytest-cov
          pytest-flake8
          flake8
          flake8-docstrings
          flake8-import-order
          pep8-naming
          flake8-import-order
        ];
        pytestFlags = [
          "--cov=${pname}"
          "--cov-fail-under=99"
          "--flake8"
        ];
      };
    };
in
{
  pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [ pythonOverlay ];

}
