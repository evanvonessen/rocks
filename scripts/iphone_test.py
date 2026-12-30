import json
import subprocess
import sys
import unittest
from pathlib import Path


def select(devices):
    return subprocess.run(
        [sys.executable, str(Path(__file__).with_name("iphone.py"))],
        input=json.dumps({"devices": devices}),
        check=False,
        text=True,
        capture_output=True,
    )


class SimulatorSelectionTests(unittest.TestCase):
    def test_device_specific_runtime_does_not_hide_a_stock_phone(self):
        result = select(
            {
                "SimRuntime.iOS-27-2-iPhone19-4": [
                    {"name": "iPhone Duo", "udid": "duo"}
                ],
                "SimRuntime.iOS-27-0": [{"name": "iPhone 18 Pro", "udid": "stock"}],
            }
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout.strip(), "stock")

    def test_compares_numeric_versions_before_device_suffixes(self):
        result = select(
            {
                "SimRuntime.iOS-27-9": [{"name": "iPhone 18 Pro", "udid": "older"}],
                "SimRuntime.iOS-27-10-iPhone19-4": [
                    {"name": "iPhone 18", "udid": "newer"}
                ],
            }
        )
        self.assertEqual(result.stdout.strip(), "newer")

    def test_leaves_custom_devices_alone(self):
        result = select(
            {"SimRuntime.iOS-27-0": [{"name": "Work phone", "udid": "work"}]}
        )
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("SIMULATOR_ID", result.stderr)


if __name__ == "__main__":
    unittest.main()
