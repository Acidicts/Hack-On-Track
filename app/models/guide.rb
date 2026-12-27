class Guide
  NotFound = Class.new(StandardError)
  Section = Data.define(:name, :body)

  DIR = Rails.root.join("app/assets/guides")
  NAMES = %w[blog].freeze # page order, and the allowlist
  MARKER = /^##[ \t]+(.+?)[ \t]*\r?$\n?/

  attr_reader :name, :intro, :sections

  def self.find(name)
    name = name.to_s
    raise NotFound, name unless NAMES.include?(name)

    new(DIR.join("#{name}.md").read(encoding: "UTF-8"), name: name)
  rescue Errno::ENOENT
    raise NotFound, name
  end

  def initialize(source, name: nil)
    @name = name
    intro, *rest = source.split(MARKER)
    @intro = intro.to_s.strip
    @sections = rest.each_slice(2).map { |name, body| Section.new(name, body.to_s.strip) }
  end

  def step_count
    sections.sum { |section| section.body.scan(/^###?[ \t]/).size }
  end
end
