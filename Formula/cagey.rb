class Cagey < Formula
  desc "macOS Seatbelt sandbox and local credential proxy for CLI coding agents"
  homepage "https://bgeesaman.github.io/cagey/"
  url "https://github.com/bgeesaman/cagey/archive/refs/tags/v0.3.2.tar.gz"
  sha256 "6f09cff640872459e4be12cf2e3cc3496767e7a39c3f4f83a0fded1d59346daa"
  license "Apache-2.0"
  head "https://github.com/bgeesaman/cagey.git", branch: "main"

  depends_on "go" => :build
  depends_on :macos => :sonoma

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w -X main.version=#{version}"), "./cmd/cagey"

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
    assert_match version.to_s, shell_output("#{bin}/cagey --version")
    system bin/"cagey-ui", "--self-test"
  end
end
