# typed: strict
# frozen_string_literal: true

require "extend/os/mac/cask/artifact/relocated" if OS.mac?
require "extend/os/linux/cask/artifact/relocated" if OS.linux?
