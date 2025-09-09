# typed: strict
# frozen_string_literal: true

module OS
  module Mac
    module Cask
      module Artifact
        # macOS-specific overrides for Relocated artifacts.
        # On macOS, we use the default behavior for extended attributes.
        module Relocated
          extend T::Helpers

          requires_ancestor { ::Cask::Artifact::Relocated }

          # macOS keeps the default behavior for add_altname_metadata
          # No overrides needed - uses the base implementation with xattr
        end
      end
    end
  end
end

# On macOS, we don't need to override anything, so no prepend is necessary
