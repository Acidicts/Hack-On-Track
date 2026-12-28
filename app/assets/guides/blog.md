```meta
{
  "title": "Make A Blog",
  "description": "Learn to make a blog using ruby on rails",
  "difficulty": "beginner",
  "tags": ["ruby", "rails", "beginner"],
  "time_estimate": "8 hours",
  "finished": false
}
```

# Make a Blog

Learn to make a Blog using Ruby on Rails!

~ Time will be deflated unless you add your own features <3

## Getting Ruby

Getting ruby ready

### Downloading Ruby

So we are going to use mise as this is recommended.

Choose by you operating system:
- [Windows](/guides/blog#chapter-1-getting-ruby-windows-2)
- [MacOS](/guides/blog#chapter-1-getting-ruby-macos-3)
- [Ubuntu](/guides/blog#chapter-1-getting-ruby-ubuntu-4)

### Windows

The Windows Subsystem for Linux (WSL) will provide the best experience for Ruby on Rails development on Windows. It runs Ubuntu inside of Windows which allows you to work in an environment that is close to what your servers will run in production.

You will need Windows 11 or Windows 10 version 2004 and higher (Build 19041 and higher).

Open PowerShell or Windows Command Prompt and run:

```
$ wsl --install --distribution Ubuntu-24.04
```

You may need to reboot during the installation process.

Once installed, you can open Ubuntu from the Start menu. Enter a username and password for your Ubuntu user when prompted.

Then run the following commands:

```
# Install dependencies with apt
$ sudo apt update
$ sudo apt install build-essential rustc libssl-dev libyaml-dev zlib1g-dev libgmp-dev

# Install Mise version manager
$ curl https://mise.run | sh
$ echo 'eval "$(~/.local/bin/mise activate bash)"' >> ~/.bashrc
$ source ~/.bashrc

# Install Ruby globally with Mise
$ mise use -g ruby@4.0.10
```

<a title="Next Step - Verify Installation" href="/guides/blog#chapter-1-getting-ruby-check-it-is-installed-5" class="btn btn-secondary">Next Step</a>

### MacOS

You'll need macOS Catalina 10.15 or newer to follow these instructions.

For macOS, you'll need Xcode Command Line Tools and Homebrew to install dependencies needed to compile Ruby.

Open Terminal and run the following commands:

```
# Install Xcode Command Line Tools
$ xcode-select --install

# Install Homebrew and dependencies
$ /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
$ echo 'export PATH="/opt/homebrew/bin:$PATH"' >> ~/.zshrc
$ source ~/.zshrc
$ brew install openssl@3 libyaml gmp rust

# Install Mise version manager
$ curl https://mise.run | sh
$ echo 'eval "$(~/.local/bin/mise activate)"' >> ~/.zshrc
$ source ~/.zshrc

# Install Ruby globally with Mise
$mise use -g ruby@4.0.10
```

<a title="Next Step - Verify Installation" href="/guides/blog#chapter-1-getting-ruby-check-it-is-installed-5" class="btn btn-secondary">Next Step</a>

### Ubuntu

You'll need Ubuntu Jammy 22.04 or newer to follow these instructions.

Open Terminal and run the following commands:

```
# Install dependencies with apt
$ sudo apt update
$ sudo apt install build-essential rustc libssl-dev libyaml-dev zlib1g-dev libgmp-dev git

# Install Mise version manager
$ curl https://mise.run | sh
$ echo 'eval "$(~/.local/bin/mise activate)"' >> ~/.bashrc
$ source ~/.bashrc

# Install Ruby globally with Mise
$ mise use -g ruby@4.0.10
```

<a title="Next Step - Verify Installation" href="/guides/blog#chapter-1-getting-ruby-check-it-is-installed-5" class="btn btn-secondary">Next Step</a>

### Check it is installed

Once Ruby is installed, you can verify it works by running:

```
$ ruby --version
ruby 4.0.10
```

## Installing Rails
Now we got ruby the main show is rails!

### The magic of gems
A "gem" in Ruby is a self-contained package of a library or Ruby program. We can use Ruby's gem command to install the latest version of Rails and its dependencies from RubyGems.org.

Run the following command to install the latest Rails and make it available in your terminal:
```
$ gem install rails
```

### Check Rails is Installed
```
$ rails --version
```

## Making the Rails App
Time to start making the actual app!

### Make the App

Run
```
rails new blog
```

Well you could call it anything just replace blog with what you want the app`rails new <name>`

### Open The folder
You need to be in the folder to code

```
cd blog
```

Now just cd into you project in my case it is blog