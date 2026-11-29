class BothubMcp < Formula
  desc "MCP server for BotHub: image and music generation with local preparation and explicit paid execution"
  homepage "https://gitlab.com/thepax/bothub-mcp"
  version "1.18.0"
  license "AGPL-3.0-only"

  # Releases publish prebuilt archives with permanent download links:
  # darwin/arm64 and linux/arm64 tar.gz, checksums in the release's
  # SHA256SUMS.txt. Platforms without a prebuilt archive — Intel macs,
  # amd64 linux — fall back to building the release tag from source.
  if OS.mac? && Hardware::CPU.arm?
    url "https://gitlab.com/thepax/bothub-mcp/-/releases/v#{version}/downloads/bothub-mcp-v#{version}-darwin-arm64.tar.gz"
    sha256 "4127c8e589b52c226330e468161f4a0136afe13a1d7b9e6b4e72422f643a47ce"
  elsif OS.linux? && Hardware::CPU.arm?
    url "https://gitlab.com/thepax/bothub-mcp/-/releases/v#{version}/downloads/bothub-mcp-v#{version}-linux-arm64.tar.gz"
    sha256 "f360746b5d2a0c2827694d1f7b84f24c89bd1e1540c185f9f0581347f5f63909"
  else
    url "https://gitlab.com/thepax/bothub-mcp/-/archive/v#{version}/bothub-mcp-v#{version}.tar.gz"
    sha256 "48f7ca5afa2d4cac74058dceb2ef30e61ea0a0890928df9fa600b106b8564d47"
    depends_on "go" => :build
  end

  # GitLab's anonymous API and web feeds are aggressively rate-limited
  # (HTTP 429), so version discovery goes through plain git: ls-remote on
  # tags is exempt from the API throttle.
  livecheck do
    url "https://gitlab.com/thepax/bothub-mcp.git"
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :git
  end

  def install
    # Prebuilt archives carry the binary named bothub-mcp-v<version>-<os>-arm64
    # at the archive root; the source tarball has no such file.
    prebuilt = Dir["bothub-mcp-v#{version}-*"].find { |f| File.file?(f) && File.executable?(f) }
    if prebuilt
      bin.install prebuilt => "bothub-mcp"
    else
      system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/bothub-mcp"
    end
  end

  test do
    # --version answers before any environment configuration is read.
    assert_equal version, shell_output("#{bin}/bothub-mcp --version").strip
  end
end
