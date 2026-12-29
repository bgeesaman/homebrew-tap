class Cagey < Formula
  desc "macOS Seatbelt sandbox and local credential proxy for CLI coding agents"
  homepage "https://bgeesaman.github.io/cagey/"
  url "https://github.com/bgeesaman/cagey/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "6503b1bc03c4c5a296c0bd8e3242e8184b8ef8d0defa4116bf39a3b36bbc913e"
  license "Apache-2.0"
  head "https://github.com/bgeesaman/cagey.git", branch: "main"

  depends_on "go" => :build
  depends_on :macos => :sonoma

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w"), "./cmd/cagey"

    system "swift", "build",
           "--package-path", "macos/CageyUI",
           "--configuration", "release",
           "--disable-sandbox"
    libexec.install "macos/CageyUI/.build/release/cagey-ui"
    bin.install_symlink libexec/"cagey-ui"
  end

  service do
    run [opt_bin/"cagey", "daemon"]
    keep_alive true
    working_dir var
    log_path var/"log/cagey.log"
    error_log_path var/"log/cagey.log"
  end

  test do
    ENV["CAGEY_HOME"] = testpath/"cagey_home"
    assert_match "cagey", shell_output("#{bin}/cagey --help")
    system bin/"cagey-ui", "--self-test"
  end
end
