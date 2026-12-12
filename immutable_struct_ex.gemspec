# frozen_string_literal: true

lib = File.expand_path('lib', __dir__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)
require 'immutable_struct_ex/version'

Gem::Specification.new do |spec|
  spec.name          = 'immutable_struct_ex'
  spec.version       = ImmutableStructEx::VERSION
  spec.authors       = ['Gene M. Angelo, Jr.']
  spec.email         = ['public.gma@gmail.com']

  spec.summary       = 'Creates an immutable struct in one step.'
  spec.description   = 'Creates and initializes Ruby Struct records in one step, ' \
    'with protected field writers, shallow values, and Hash/Struct comparison.'
  spec.homepage      = 'https://github.com/gangelo/immutable_struct_ex'
  spec.license       = 'MIT'
  spec.required_ruby_version = Gem::Requirement.new('>= 3.3', '< 4.1')
  spec.metadata = {
    'source_code_uri' => spec.homepage,
    'changelog_uri' => "#{spec.homepage}/blob/main/CHANGELOG.md",
    'bug_tracker_uri' => "#{spec.homepage}/issues",
    'rubygems_mfa_required' => 'true'
  }
  spec.files = Dir['lib/**/*.rb', 'README.md', 'CHANGELOG.md', 'LICENSE.txt', 'CODE_OF_CONDUCT.md'].sort
  spec.require_paths = ['lib']

  spec.post_install_message = <<~POST_INSTALL
    Thank you for installing immutable_struct_ex.

    View the immutable_struct_ex README.md here: https://github.com/gangelo/immutable_struct_ex
    View the immutable_struct_ex CHANGELOG.md: https://github.com/gangelo/immutable_struct_ex/blob/main/CHANGELOG.md

                *
               ***
             *******
            *********
     ***********************
        *****************
          *************
         ******* *******
        *****       *****
       ***             ***
      **                 **

    Using immutable_struct_ex? immutable_struct_ex is made available free of charge. Please consider giving this gem a STAR on GitHub as well as sharing it with your fellow developers on social media.

    Knowing that immutable_struct_ex is being used and appreciated is a great motivator to continue developing and improving immutable_struct_ex.

    >>> Star it on github: https://github.com/gangelo/immutable_struct_ex
    >>> Share on social media: https://rubygems.org/gems/immutable_struct_ex

    Thank you!

    <3 Gene
  POST_INSTALL
end
