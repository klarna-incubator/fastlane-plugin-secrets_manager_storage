require "fastlane/plugin/secrets_manager_storage/version"
require_relative "./secrets_manager_storage/storage"

Match::Storage.register_backend(
  type: "secrets_manager",
  storage_class: ::Fastlane::SecretsManagerStorage::Storage,
)
Match::Encryption.register_backend(type: "secrets_manager") { nil }

module Fastlane
  module SecretsManagerStorage
    # TODO: set to the first fastlane release with fastlane/fastlane#30672, which accepts storage modes and
    # options added by plugins. Until then the workarounds below always apply.
    FASTLANE_NATIVE_STORAGE_PLUGINS_VERSION = "2.999.0"

    def self.patch_fastlane?
      Gem::Version.new(Fastlane::VERSION) < Gem::Version.new(FASTLANE_NATIVE_STORAGE_PLUGINS_VERSION)
    end
  end
end

# Before FASTLANE_NATIVE_STORAGE_PLUGINS_VERSION, Match::Options.append_option exists but assumes available_options
# memoizes (but it doesn't) so we'll fix it to memoize
module MemoizeAvailableOptions
  def available_options
    @available_options ||= super
  end
end
Match::Options.singleton_class.prepend(MemoizeAvailableOptions) if Fastlane::SecretsManagerStorage.patch_fastlane?

Match::Options.append_option(
  FastlaneCore::ConfigItem.new(
    key: :secrets_manager_path_prefix,
    env_name: "MATCH_SECRETS_MANAGER_PATH_PREFIX",
    description: "The prefix to be used for all Secrets Manager Secrets",
    optional: true,
    type: String,
  ),
)
Match::Options.append_option(
  FastlaneCore::ConfigItem.new(
    key: :secrets_manager_tags,
    env_name: "MATCH_SECRETS_MANAGER_TAGS",
    description: "tags which are used when creating a new secret in Secrets Manager",
    optional: true,
    type: Hash,
  ),
)
Match::Options.append_option(
  FastlaneCore::ConfigItem.new(
    key: :secrets_manager_region,
    env_name: "MATCH_SECRETS_MANAGER_REGION",
    description: "The prefix to be used for all Secrets Manager Secrets",
    optional: true,
    type: String,
  ),
)

# Fastlane will complain if a plugin doesn't include any actions. Thus, we have to include an action in the right way
# so it won't complain
module Fastlane
  module SecretsManagerStorage
    def self.all_classes
      Dir[File.expand_path("**/{actions}/*.rb", File.dirname(__FILE__))]
    end
  end
end

# By default we want to import all available actions and helpers
# A plugin can contain any number of actions and plugins
Fastlane::SecretsManagerStorage.all_classes.each { |current| require current }

# Before FASTLANE_NATIVE_STORAGE_PLUGINS_VERSION, Fastlane/Match does not actually support adding backends via a plugin
# since it hard-codes the allowed storage modes. This code simply monkey-patches Fastlane/Match to respond with all
# registered storage modes
if Fastlane::SecretsManagerStorage.patch_fastlane?
  module Match
    def self.storage_modes
      Storage.backends.keys
    end

    class Setup
      def storage_options
        ::Match::Storage.backends.keys
      end
    end
  end
end
