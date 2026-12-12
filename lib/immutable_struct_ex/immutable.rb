# frozen_string_literal: true

module ImmutableStructEx
  # Protects field writers without freezing values or preventing extensions.
  module Immutable
    class << self
      # Removes field writers from this object after initialization completes.
      # @param struct [Struct] the record to protect
      # @return [void]
      def extended(struct)
        # Fields may shadow the usual Struct and Object protocol methods.
        members = Struct.instance_method(:members).bind_call(struct)
        singleton_class = Object.instance_method(:singleton_class).bind_call(struct)
        setters = [:[]=, *members.map { |member| :"#{member}=" }].uniq
        singleton_class.undef_method(*setters)
      end
    end

    private

    # Ruby's dup omits singleton methods, so the copy needs its own writer guard.
    def initialize_dup(other)
      super
      Object.instance_method(:extend).bind_call(self, Immutable)
    end
  end
end
