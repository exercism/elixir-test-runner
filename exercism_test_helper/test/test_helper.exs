# The formatter requires JSON_REPORT_DIR. These tests run with Mix, so the
# report goes in the app's build folder.
System.put_env("JSON_REPORT_DIR", System.get_env("JSON_REPORT_DIR") || Mix.Project.app_path())

ExUnit.configure(formatters: [JSONFormatter, ExUnit.CLIFormatter], seed: 0)
ExUnit.start()
