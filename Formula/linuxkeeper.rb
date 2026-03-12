class Linuxkeeper < Formula
  desc "Linux audio keep-alive daemon"
  homepage "https://github.com/Maximedaniel56/linuxkeeper"
  url "https://github.com/Maximedaniel56/linuxkeeper/archive/refs/heads/main.tar.gz"
  version "1.0.0"
  license "MIT"

  depends_on "cmake" => :build
  depends_on "pkg-config" => :build

  on_linux do
    depends_on "alsa-lib"
    depends_on "pulseaudio"
  end

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build", "--prefix", prefix

    bin.install "build/linuxkeeper"
    etc.install "linuxkeeper.toml.example" => "linuxkeeper/config.toml.example"
    (lib/"systemd/user").install "linuxkeeper.service"
  end

  def caveats
    <<~EOS
      To start linuxkeeper as a systemd user service:

        systemctl --user enable linuxkeeper.service
        systemctl --user start linuxkeeper.service

      Before starting, copy the example configuration:

        mkdir -p ~/.config/linuxkeeper
        cp #{etc}/linuxkeeper/config.toml.example ~/.config/linuxkeeper/config.toml
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/linuxkeeper --version", 0)
  end
end
