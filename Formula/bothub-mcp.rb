class BothubMcp < Formula
  desc "MCP server for BotHub: image and music generation with local preparation and explicit paid execution"
  homepage "https://gitlab.com/thepax/bothub-mcp"
  version "1.18.1"
  license "AGPL-3.0-only"

  # Releases publish prebuilt archives with permanent download links:
  # darwin/arm64 and linux/arm64 tar.gz, checksums in the release's
  # SHA256SUMS.txt. Platforms without a prebuilt archive — Intel macs,
  # amd64 linux — fall back to building the release tag from source.
  if OS.mac? && Hardware::CPU.arm?
    url "https://gitlab.com/thepax/bothub-mcp/-/releases/v#{version}/downloads/bothub-mcp-v#{version}-darwin-arm64.tar.gz"
    sha256 "c236701231e1e167f5a68845a8bc341bd7116a5ee44356529c0fbfe0688fdaf2"
  elsif OS.linux? && Hardware::CPU.arm?
    url "https://gitlab.com/thepax/bothub-mcp/-/releases/v#{version}/downloads/bothub-mcp-v#{version}-linux-arm64.tar.gz"
    sha256 "914f2c999f721d0b0e7122293065b0903b44cc7d40d90a7a309378b9a0b0d281"
  else
    url "https://gitlab.com/thepax/bothub-mcp/-/archive/v#{version}/bothub-mcp-v#{version}.tar.gz"
    sha256 "745938162a2bf0072772b47f9e45c9aba05f07c53306e6769467d206b5cc95e6"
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
