# frozen_string_literal: true

require 'immutable_struct_ex/version'
require 'immutable_struct_ex/comparable'
require 'immutable_struct_ex/immutable'

# Defines the methods used to create/manage the ImmutableStructEx struct.
module ImmutableStructEx
  class << self
    # Creates a record with protected field writers and value-based comparison.
    #
    # Values retain their original references; they are not recursively frozen.
    # @param hash [Hash] fields with String or Symbol keys
    # @yield [struct_class] the generated class, for custom methods and initialization
    # @yieldparam struct_class [Class<Struct>] the generated record class
    # @return [Struct] the initialized record
    def new(**hash, &)
      struct_class = Struct.new(nil, *hash.keys, keyword_init: true, &)
      # Class-level mixins survive dup; writer protection runs after initialization.
      struct_class.prepend Comparable
      struct_class.include Immutable
      struct_object = struct_class.new(**hash)
      Object.instance_method(:extend).bind_call(struct_object, Immutable)
    end
  end
end
