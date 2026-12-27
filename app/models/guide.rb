class Guide
  NotFound = Class.new(StandardError)
  Section = Data.define(:name, :body)

  DIR = Rails.root.join("app/assets/guides")
  NAMES = %w[getting_started].freeze # page order, and the allowlist
  MARKER = /^#--[ \t]*(.+?)[ \t]*--#[ \t]*\r?$\n?/

  attr_reader :intro, :sections

  def self.find(name)
    raise NotFound, name unless NAMES.include?(name.to_s)

    new(DIR.join("#{name}.md").read(encoding: "UTF-8"))
  end

  def initialize(source)
    intro, *rest = source.split(MARKER)
    @intro = intro.to_s.strip
    @sections = rest.each_slice(2).map { |name, body| Section.new(name, body.to_s.strip) }
  end
end
