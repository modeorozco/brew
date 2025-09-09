# typed: strict
# frozen_string_literal: true

module OS
  module Linux
    module Cask
      module Artifact
        # Linux-specific overrides for Relocated artifacts.
        # Extended attributes work differently on Linux compared to macOS.
        module Relocated
          extend T::Helpers

          requires_ancestor { ::Cask::Artifact::Relocated }

          # On Linux, extended attributes work differently than macOS and the macOS-specific
          # metadata used for Spotlight search is not applicable. This method is a no-op on Linux.
          sig { params(file: Pathname, altname: T.any(String, Pathname), command: T.nilable(SystemCommand::Runner)).void }
          def add_altname_metadata(file, altname, command: nil)
            # Do nothing on Linux - extended attributes for Spotlight metadata are not applicable
          end
        end
      end
    end
  end
end

Cask::Artifact::Relocated.prepend(OS::Linux::Cask::Artifact::Relocated)
