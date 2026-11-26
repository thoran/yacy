# test/YaCy/Release_test.rb

lib_dir = File.expand_path(File.join('..', '..', '..', 'lib'), __FILE__)
$LOAD_PATH.unshift(lib_dir) unless $LOAD_PATH.include?(lib_dir)

require 'fileutils'
require 'minitest/autorun'
require 'tmpdir'
require 'YaCy/Release'

describe YaCy::Release do
  let(:dir){Dir.mktmpdir}
  let(:latest){'yacy_v1.942_202608150808_f9c4b9700.dmg'}

  # A platform as YaCy::Release is given one, with YaCy's scripts in dir, and latest as download.yacy.net's latest.
  let(:yacy) do
    scripts_dir = dir
    latest_filename = latest
    Module.new do
      include YaCy::Release
      extend self
      define_method(:yacy_scripts_dir){scripts_dir}
      define_method(:latest_yacy_filename){latest_filename}
    end
  end

  def installed(release)
    FileUtils.mkdir_p(File.join(dir, 'defaults'))
    File.write(File.join(dir, 'defaults', 'yacyBuild.properties'), "Version = 1.942\nReleaseStub = #{release}\ndstamp = 20260815\n")
  end

  after do
    FileUtils.rm_rf(dir)
  end

  describe ".installed_yacy_release" do
    it "is the ReleaseStub in YaCy's build properties" do
      installed('yacy_v1.940_202405270005_70454654f')
      expect(yacy.installed_yacy_release).must_equal 'yacy_v1.940_202405270005_70454654f'
    end

    it "is nil where there are no build properties" do
      expect(yacy.installed_yacy_release).must_be_nil
    end
  end

  describe ".latest_yacy_release" do
    it "is the disk image's name less .dmg" do
      expect(yacy.latest_yacy_release).must_equal 'yacy_v1.942_202608150808_f9c4b9700'
    end

    describe "from a tarball" do
      let(:latest){'yacy_v1.942_202608150808_f9c4b9700.tar.gz'}

      it "is the tarball's name less .tar.gz" do
        expect(yacy.latest_yacy_release).must_equal 'yacy_v1.942_202608150808_f9c4b9700'
      end
    end
  end

  describe ".newer_yacy_available?" do
    it "is true where the latest is a newer version" do
      installed('yacy_v1.940_202405270005_70454654f')
      expect(yacy.newer_yacy_available?).must_equal true
    end

    it "is true where the latest is the same version built later" do
      installed('yacy_v1.942_202607010000_0123456789')
      expect(yacy.newer_yacy_available?).must_equal true
    end

    it "is false where the latest is installed" do
      installed('yacy_v1.942_202608150808_f9c4b9700')
      expect(yacy.newer_yacy_available?).must_equal false
    end

    it "is false where what's installed is newer than the latest" do
      installed('yacy_v1.950_202609010000_0123456789')
      expect(yacy.newer_yacy_available?).must_equal false
    end

    it "compares versions as numbers, not as text" do
      installed('yacy_v1.94_202608150808_f9c4b9700')
      expect(yacy.newer_yacy_available?).must_equal true
    end

    it "is true where what's installed can't be told" do
      expect(yacy.newer_yacy_available?).must_equal true
    end
  end

  describe ".give_yacy_upgrade" do
    it "says from which release to which" do
      installed('yacy_v1.940_202405270005_70454654f')
      out, _ = capture_io{yacy.give_yacy_upgrade}
      expect(out).must_equal "Upgrading YaCy from 1.940 of 20240527 to 1.942 of 20260815.\n"
    end

    it "says the release installed is unknown where it can't be told" do
      out, _ = capture_io{yacy.give_yacy_upgrade}
      expect(out).must_equal "Upgrading YaCy from an unknown release to 1.942 of 20260815.\n"
    end
  end

  describe ".give_yacy_latest" do
    it "says which release is installed, and that there's nothing newer" do
      installed('yacy_v1.942_202608150808_f9c4b9700')
      out, _ = capture_io{yacy.give_yacy_latest}
      expect(out).must_equal "YaCy 1.942 of 20260815 is installed, and download.yacy.net has nothing newer.\n"
    end
  end
end
