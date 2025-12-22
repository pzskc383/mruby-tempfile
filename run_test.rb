#!/usr/bin/env ruby
#
# mrbgems test runner
#

gemname = File.basename(File.dirname(File.expand_path __FILE__))

if __FILE__ == $0
  repository, dir = 'https://github.com/mruby/mruby.git', 'tmp/mruby'

  build_args = ARGV
  build_args = ['all', 'test']  if build_args.nil? or build_args.empty?
  config_path = File.expand_path(__FILE__)

  Dir.mkdir 'tmp'  unless Dir.exist?('tmp')
  unless File.exist?(dir)
    system('git', 'clone', repository, dir) || exit(false)
  end

  result = Dir.chdir(dir) do
    env = { 'MRUBY_CONFIG' => config_path }
    system(env, 'ruby', 'minirake', *build_args)
  end
  exit result
end

MRuby::Build.new do |conf|
  toolchain :gcc
  conf.gembox 'default'

  conf.gem File.expand_path(File.dirname(__FILE__))
  process_repo = ENV['MRUBY_PROCESS_REPO']
  if process_repo && !process_repo.empty?
    conf.gem github: process_repo
  end
  if conf.respond_to?(:gems) && conf.gems.respond_to?(:delete_if)
    conf.gems.delete_if { |g| g.name == 'mruby-onig-regexp' }
  end

  conf.enable_test
end
