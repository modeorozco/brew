# typed: strict
# frozen_string_literal: true

module OS
  module Linux
    module Cask
      module Artifact
        module Relocated
          extend T::Helpers

          requires_ancestor { ::Cask::Artifact::Relocated }

          sig { params(file: T.untyped, altname: T.untyped, command: T.untyped).returns(NilClass) }
          def add_altname_metadata(file, altname, command: nil)
            # No-op on Linux: xattr extended attributes not supported
          end
        end
      end
    end
  end
end

Cask::Artifact::Relocated.prepend(OS::Linux::Cask::Artifact::Relocated)
