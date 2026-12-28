class Guide
  NotFound = Class.new(StandardError)
  Section = Data.define(:name, :body)

  DIR = Rails.root.join("app/assets/guides")
  NAMES = %w[blog].freeze # page order, and the allowlist
  MARKER = /^##[ \t]+(.+?)[ \t]*\r?$\n?/
  METADATA_BLOCK = /^```meta[ \t]*\r?\n(.*?)^```[ \t]*\r?$/m

  attr_reader :name, :intro, :sections, :metadata

  def self.find(name)
    name = name.to_s
    raise NotFound, name unless NAMES.include?(name)

    new(DIR.join("#{name}.md").read(encoding: "UTF-8"), name: name)
  rescue Errno::ENOENT
    raise NotFound, name
  end

  def initialize(source, name: nil)
    @name = name
    @metadata = {}
    source = source.gsub(METADATA_BLOCK) do
      @metadata.merge!(JSON.parse(Regexp.last_match(1), symbolize_names: true))
      ""
    end

    intro, *rest = source.split(MARKER)
    @intro = intro.to_s.strip
    @sections = rest.each_slice(2).map { |name, body| Section.new(name, body.to_s.strip) }
  end

  def step_count
    sections.sum { |section| section.body.scan(/^###?[ \t]/).size }
  end
end
