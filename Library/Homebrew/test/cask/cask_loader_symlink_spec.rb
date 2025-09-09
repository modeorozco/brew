# frozen_string_literal: true

require "tmpdir"

RSpec.describe Cask::CaskLoader::FromPathLoader, :cask do
  describe "loading from symlinked taps" do
    let(:tap_name) { "testuser/homebrew-testtap" }
    let(:cask_token) { "testcask" }
    
    around do |example|
      with_custom_tmpdir do |tmpdir|
        @tmpdir = tmpdir
        example.run
      ensure
        @tmpdir = nil
      end
    end

    def with_custom_tmpdir
      Dir.mktmpdir do |tmpdir|
        yield tmpdir
      end
    end

    let(:real_tap_path) { File.join(@tmpdir, "real_tap") }
    let(:homebrew_prefix) { File.join(@tmpdir, "homebrew") }
    let(:taps_dir) { File.join(homebrew_prefix, "Library", "Taps", "testuser") }
    let(:symlinked_tap_path) { File.join(taps_dir, "homebrew-testtap") }
    let(:cask_file_path) { File.join(symlinked_tap_path, "Casks", "#{cask_token}.rb") }

    let(:cask_content) do
      <<~RUBY
        cask "#{cask_token}" do
          version "1.0.0"
          sha256 "1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef"

          url "https://example.com/#{cask_token}-\#{version}.dmg"
          name "Test Cask"
          desc "A test cask for symlink testing"
          homepage "https://example.com"

          app "TestCask.app"
        end
      RUBY
    end

    before do
      # Create real tap directory structure
      FileUtils.mkdir_p(File.join(real_tap_path, "Casks"))
      File.write(File.join(real_tap_path, "Casks", "#{cask_token}.rb"), cask_content)

      # Create homebrew prefix structure
      FileUtils.mkdir_p(taps_dir)

      # Create symlink to the tap (this simulates what setup-homebrew does)
      FileUtils.ln_s(real_tap_path, symlinked_tap_path)

      # Set HOMEBREW_LIBRARY to our test prefix for the security check
      stub_const("HOMEBREW_LIBRARY", Pathname(File.join(homebrew_prefix, "Library")))
    end

    context "when HOMEBREW_FORBID_PACKAGES_FROM_PATHS is enabled" do
      before do
        allow(Homebrew::EnvConfig).to receive(:forbid_packages_from_paths?).and_return(true)
      end

      it "allows loading casks from symlinked taps" do
        expect(File.exist?(cask_file_path)).to be true
        expect(File.symlink?(symlinked_tap_path)).to be true

        # The symlink path should be in the expected location
        expect(cask_file_path).to start_with(HOMEBREW_LIBRARY.join("Taps").to_s)

        # The real path should be outside the expected location
        real_cask_path = File.realpath(cask_file_path)
        expect(real_cask_path).not_to start_with(HOMEBREW_LIBRARY.join("Taps").to_s)

        # FromPathLoader should accept the symlinked path
        loader = described_class.try_new(cask_file_path)
        expect(loader).not_to be_nil
        expect(loader).to be_a(described_class)
      end

      it "can load the cask content correctly" do
        loader = described_class.try_new(cask_file_path)
        expect(loader).not_to be_nil

        cask = loader.load(config: nil)
        expect(cask).to be_a(Cask::Cask)
        expect(cask.token).to eq(cask_token)
        expect(cask.version).to eq(Version.new("1.0.0"))
      end
    end

    context "when HOMEBREW_FORBID_PACKAGES_FROM_PATHS is disabled" do
      before do
        allow(Homebrew::EnvConfig).to receive(:forbid_packages_from_paths?).and_return(false)
      end

      it "allows loading casks from symlinked taps" do
        loader = described_class.try_new(cask_file_path)
        expect(loader).not_to be_nil
        expect(loader).to be_a(described_class)
      end
    end
  end
end