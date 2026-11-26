# YaCy/Release.rb
# YaCy::Release

require 'rubygems'

module YaCy
  # Which release of YaCy is installed, and whether download.yacy.net has a newer one, given the yacy_scripts_dir() and latest_yacy_filename() of the platform including it. A release is named as YaCy names its downloads, yacy_v<version>_<date and time built>_<commit>.
  module Release
    RELEASE = /\Ayacy_v(?<version>\d+(?:\.\d+)*)_(?<built>\d{12})_/

    def yacy_build_properties_path
      File.join(yacy_scripts_dir, 'defaults', 'yacyBuild.properties')
    end

    # The ReleaseStub YaCy records in its own build properties, or nil where it doesn't.
    def installed_yacy_release
      line = File.exist?(yacy_build_properties_path) && File.foreach(yacy_build_properties_path).detect{|entry| entry =~ /\AReleaseStub\s*=/}
      line ? line.split('=', 2).last.strip : nil
    end

    def latest_yacy_release
      latest_yacy_filename.sub(/\.(dmg|tar\.gz)\z/, '')
    end

    # A release's version, then when it was built, since a version may be built more than once.
    def yacy_release_order(release)
      match = RELEASE.match(release.to_s)
      match ? [Gem::Version.new(match[:version]), match[:built]] : nil
    end

    # Where the installed release can't be told, the latest is taken to be newer.
    def newer_yacy_available?
      installed = yacy_release_order(installed_yacy_release)
      latest = yacy_release_order(latest_yacy_release)
      !installed || (latest <=> installed) == 1
    end

    def yacy_release_name(release)
      match = RELEASE.match(release.to_s)
      match ? "#{match[:version]} of #{match[:built][0, 8]}" : 'an unknown release'
    end

    def give_yacy_upgrade
      puts "Upgrading YaCy from #{yacy_release_name(installed_yacy_release)} to #{yacy_release_name(latest_yacy_release)}."
    end

    def give_yacy_latest
      puts "YaCy #{yacy_release_name(installed_yacy_release)} is installed, and download.yacy.net has nothing newer."
    end
  end
end
