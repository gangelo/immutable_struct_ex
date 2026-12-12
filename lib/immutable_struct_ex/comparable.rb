# frozen_string_literal: true

module ImmutableStructEx
  # Makes a struct comparable with another struct or hash.
  module Comparable
    # Compares the hashes returned by both objects, including custom #to_h methods.
    # @param other [Object] the value to compare
    # @return [Boolean] whether both values represent the same fields
    def ==(other)
      case other
      when Hash, Struct
        to_h == other.to_h
      else
        false
      end
    end
  end
end
