Puppet::Type.type(:haproxy_backup_cron).provide(:crontab) do
  desc "Manages cron entries for the root user via the crontab command"

  def exists?
    crontab_lines.include?(cron_line)
  end

  def create
    lines = crontab_lines.reject { |line| line.include?(resource[:command]) }
    lines << cron_line
    write_crontab(lines)
  end

  def destroy
    write_crontab(crontab_lines.reject { |line| line.include?(resource[:command]) })
  end

  private

  def cron_line
    "#{resource[:minute]} #{resource[:hour]} * * * #{resource[:command]}"
  end

  def crontab_lines
    out = `crontab -l 2>/dev/null`
    out.strip.empty? ? [] : out.lines.map(&:chomp)
  end

  def write_crontab(lines)
    IO.popen(['crontab', '-'], 'w') do |io|
      io.write(lines.join("\n") + "\n")
    end
    raise 'Failed to update crontab' unless $?.success?
  end
end
