# typed: strict
# frozen_string_literal: true

module OS
  module Linux
    module Cask
      module Artifact
        module Relocated
          extend T::Helpers

          requires_ancestor { ::Cask::Artifact::Relocated }

          def add_altname_metadata(file, altname, command: nil)
            # No-op on Linux
          end
        end
      end
    end
  end
end

Cask::Artifact::Relocated.prepend(OS::Linux::Cask::Artifact::Relocated)
