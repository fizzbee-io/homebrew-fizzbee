class Fizzbee < Formula
  desc "A formal specification language and model checker to specify distributed systems."
  homepage "https://github.com/fizzbee-io/fizzbee"
  version "0.6.0"

  if Hardware::CPU.arm?
    url "https://github.com/fizzbee-io/fizzbee/releases/download/v0.6.0/fizzbee-v0.6.0-macos_arm.tar.gz"
    sha256 "0488488dcca4c9dc56e830ae50ab51a9a23c5667bdf2ea12a24aabf08dbacb09"
  else
    url "https://github.com/fizzbee-io/fizzbee/releases/download/v0.6.0/fizzbee-v0.6.0-macos_x86.tar.gz"
    sha256 "ba67cd83938ec32db5f8ad64401c7f9e474ce6fda6fe1fe31049cda9d27b7b73"
  end

  def install
    # Install all files to libexec
    libexec.install "fizzbee"
    libexec.install "parser"
    libexec.install "fizz.env"
    libexec.install "fizz"
    libexec.install "mbt_gen.zip"

    # Create wrapper script that sets correct environment variables
    (bin/"fizz").write <<~EOS
      #!/bin/bash
      export PARSER_BIN="#{libexec}/parser/parser_bin"
      export FIZZBEE_BIN="#{libexec}/fizzbee"
      exec "#{libexec}/fizz" "$@"
    EOS
  end

  def caveats
    <<~EOS
      To install Claude Code skills for FizzBee:
        fizz install-skills
    EOS
  end

  test do
    # Test basic execution with a simple FizzBee program
    (testpath/"hello.fizz").write <<~EOS
    action Init:
      a = 0
      b = 0

    action Add:
      oneof:
        a = (a + 1) % 3
        b = (b + 1) % 3
    EOS

    # Test that the interpreter can parse and potentially execute a basic program
    system "#{bin}/fizz", "hello.fizz"
  end
end
