```meta
{
  "title": "Make A Blog",
  "description": "Learn to make a blog using ruby on rails",
  "difficulty": "beginner",
  "tags": ["ruby", "rails", "beginner"],
  "time_estimate": "1-4 hours",
  "finished": true
}
```

# Make a Blog

Learn to make a Blog using Ruby on Rails!

~ Time will be deflated unless you add your own features <3

## Getting Ruby

Getting ruby ready

### Downloading Ruby

So we are going to use mise as this is recommended.

Choose your operating system:
- [Windows](#chapter-1-getting-ruby-windows-2)
- [macOS](#chapter-1-getting-ruby-macos-3)
- [Ubuntu or Debian](#chapter-1-getting-ruby-ubuntu-4)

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
$ sudo apt install build-essential rustc libssl-dev libyaml-dev zlib1g-dev libgmp-dev git curl

# Install Mise version manager
$ curl https://mise.run | sh
$ echo 'eval "$(~/.local/bin/mise activate bash)"' >> ~/.bashrc
$ source ~/.bashrc

# Install Ruby globally with Mise
$ mise use -g ruby@4.0.10
```

<a title="Next Step - Verify Installation" href="#chapter-1-getting-ruby-check-it-is-installed-5" class="btn btn-secondary">Next Step</a>

### macOS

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
$ echo 'eval "$(~/.local/bin/mise activate zsh)"' >> ~/.zshrc
$ source ~/.zshrc

# Install Ruby globally with Mise
$ mise use -g ruby@4.0.10
```

<a title="Next Step - Verify Installation" href="#chapter-1-getting-ruby-check-it-is-installed-5" class="btn btn-secondary">Next Step</a>

### Ubuntu

You'll need Ubuntu Jammy 22.04 or newer, or Debian 13 (Trixie) or newer, to follow these instructions. The same commands work on both.

Open Terminal and run the following commands:

```
# Install dependencies with apt
$ sudo apt update
$ sudo apt install build-essential rustc libssl-dev libyaml-dev zlib1g-dev libgmp-dev git curl

# Install Mise version manager
$ curl https://mise.run | sh
$ echo 'eval "$(~/.local/bin/mise activate bash)"' >> ~/.bashrc
$ source ~/.bashrc

# Install Ruby globally with Mise
$ mise use -g ruby@4.0.10
```

<a title="Next Step - Verify Installation" href="#chapter-1-getting-ruby-check-it-is-installed-5" class="btn btn-secondary">Next Step</a>

### Check it is installed

Once Ruby is installed, you can verify it works by running:

```
$ ruby --version
ruby 4.0.10
```

If you see `ruby: command not found` or `mise: command not found`, open a new terminal and try again so your shell loads the activation line you added.

## Installing Rails
Now we got ruby the main show is rails!

### The magic of gems
A "gem" in Ruby is a self-contained package of a library or Ruby program. We can use Ruby's gem command to install Rails and its dependencies from RubyGems.org. This guide was tested with Rails 8.1, so install the latest 8.1 release:

Run the following command to install Rails and make it available in your terminal:
```
$ gem install rails --version "~> 8.1.4"
```

### Check Rails is Installed
```
$ rails --version
Rails 8.1.4.1
```

You should see `Rails 8.1.4.1` or a newer `8.1.x` release. If `rails` is not found, open a new terminal and try again.

## Making the Rails App
Time to start making the actual app!

### Make the App

Run:

```
$ rails new blog
```

The first run also installs the app's gems, including some native extensions. This can take several minutes with no output. Wait until your terminal prompt returns before continuing.

You can call it anything you like: replace `blog` with your app's name (`rails new <name>`).

### Open the folder
You need to be inside your project folder to work on it. In my case it is `blog`:

```
$ cd blog
```

Now open this folder in your code editor. If you use VS Code, you can run `code .`

### Start the server

```
$ bin/rails server
```

Open [http://localhost:3000](http://localhost:3000) in your browser. You should see the Rails welcome page!

Leave the server running, and open a **second terminal** in the same folder for the rest of the commands. To stop the server, press `Ctrl + C`.

**Using a remote machine or preview URL?** If you run the app in a container, VM, or cloud workspace, start it with:

```
$ bin/rails server -b 0.0.0.0
```

If a preview URL shows a Rails error page saying `Blocked hosts`, add the preview hostname to `config/environments/development.rb`:

```ruby
config.hosts << ".your-preview-domain.example"
```

Use your preview provider's domain, then restart the server. Do not disable the host check.

## Creating Posts
A blog needs posts. Rails splits this into three parts: the **model** (your data), the **controller** (the logic) and the **views** (the pages).

### The Post model

```
$ bin/rails generate model Post title:string body:text
$ bin/rails db:migrate
```

The first command describes a `posts` table. The second one actually creates it in your database.

### Try the console
The console lets you play with your data:

```
$ bin/rails console
```

Then type:

```ruby
Post.create(title: "Hello World", body: "My first post!")
Post.all
exit
```

### Routes
Routes decide which code runs for each URL. Open `config/routes.rb` and add these two lines inside the `do ... end` block:

```ruby
root "posts#index"
resources :posts
```

`resources :posts` gives you all the URLs needed to list, show, create, edit and delete posts.

### The controller

```
$ bin/rails generate controller Posts --skip-routes
```

Replace everything in `app/controllers/posts_controller.rb` with:

```ruby
class PostsController < ApplicationController
  before_action :set_post, only: %i[show edit update destroy]

  def index
    @posts = Post.order(created_at: :desc)
  end

  def show
  end

  def new
    @post = Post.new
  end

  def create
    @post = Post.new(post_params)

    if @post.save
      redirect_to @post, notice: "Post created!"
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @post.update(post_params)
      redirect_to @post, notice: "Post updated!"
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @post.destroy
    redirect_to root_path, notice: "Post deleted.", status: :see_other
  end

  private

  def set_post
    @post = Post.find(params[:id])
  end

  def post_params
    params.expect(post: [:title, :body])
  end
end
```

`post_params` is a safety check: it only lets the title and body through from the form.

## Building the Pages
Create the following files inside `app/views/posts/`.

### The home page
`app/views/posts/index.html.erb`

```erb
<h1>My Blog</h1>

<%= link_to "New post", new_post_path %>

<% @posts.each do |post| %>
  <article>
    <h2><%= link_to post.title, post %></h2>
    <p><%= truncate(post.body, length: 150) %></p>
    <small><%= post.created_at.strftime("%d %B %Y") %></small>
  </article>
<% end %>
```

### A single post
`app/views/posts/show.html.erb`

```erb
<h1><%= @post.title %></h1>
<small><%= @post.created_at.strftime("%d %B %Y") %></small>

<%= simple_format @post.body %>

<%= link_to "Edit", edit_post_path(@post) %>
<%= button_to "Delete", @post, method: :delete,
      form: { data: { turbo_confirm: "Are you sure?" } } %>
<%= link_to "Back", root_path %>
```

### The form
Making and editing a post use the same form, so we write it once. This is called a **partial**, and its file name starts with `_`.

`app/views/posts/_form.html.erb`

```erb
<%= form_with model: post do |form| %>
  <% if post.errors.any? %>
    <ul>
      <% post.errors.full_messages.each do |message| %>
        <li><%= message %></li>
      <% end %>
    </ul>
  <% end %>

  <div>
    <%= form.label :title %>
    <%= form.text_field :title %>
  </div>

  <div>
    <%= form.label :body %>
    <%= form.textarea :body, rows: 10 %>
  </div>

  <%= form.submit %>
<% end %>
```

### New and Edit

`app/views/posts/new.html.erb`

```erb
<h1>New post</h1>
<%= render "form", post: @post %>
<%= link_to "Back", root_path %>
```

`app/views/posts/edit.html.erb`

```erb
<h1>Edit post</h1>
<%= render "form", post: @post %>
<%= link_to "Back", @post %>
```

### Show messages
To see messages like "Post created!", open `app/views/layouts/application.html.erb` and replace `<%= yield %>` with:

```erb
<main>
  <p class="notice"><%= notice %></p>
  <p class="alert"><%= alert %></p>
  <%= yield %>
</main>
```

Refresh your browser. You can now create, edit and delete posts!

### Stop empty posts
Open `app/models/post.rb` and add some **validations**:

```ruby
class Post < ApplicationRecord
  validates :title, presence: true
  validates :body, presence: true
end
```

Try saving an empty post. You should see error messages.

## Adding Comments
Let your readers reply!

### The Comment model

```
$ bin/rails generate model Comment post:references name:string body:text
$ bin/rails db:migrate
```

`post:references` links each comment to a post. Now tell the post about its comments by adding this line to `app/models/post.rb`, inside the class:

```ruby
has_many :comments, dependent: :destroy
```

And in `app/models/comment.rb`:

```ruby
class Comment < ApplicationRecord
  belongs_to :post

  validates :name, presence: true
  validates :body, presence: true
end
```

### Comment routes
In `config/routes.rb`, change `resources :posts` to:

```ruby
resources :posts do
  resources :comments, only: %i[create destroy]
end
```

### Comment controller

```
$ bin/rails generate controller Comments --skip-routes
```

Replace `app/controllers/comments_controller.rb` with:

```ruby
class CommentsController < ApplicationController
  before_action :set_post
  rate_limit to: 5, within: 1.minute, only: :create

  def create
    comment = @post.comments.new(comment_params)

    if comment.save
      redirect_to @post, notice: "Comment added!"
    else
      redirect_to @post, alert: comment.errors.full_messages.to_sentence
    end
  end

  def destroy
    @post.comments.find(params[:id]).destroy
    redirect_to @post, notice: "Comment deleted.", status: :see_other
  end

  private

  def set_post
    @post = Post.find(params[:post_id])
  end

  def comment_params
    params.expect(comment: [:name, :body])
  end
end
```

`rate_limit` stops someone from spamming you with lots of comments at once.

### Show the comments
Add this to the bottom of `app/views/posts/show.html.erb`:

```erb
<h2>Comments</h2>

<% @post.comments.each do |comment| %>
  <div class="comment">
    <strong><%= comment.name %></strong>
    <p><%= comment.body %></p>
    <%= button_to "Delete comment", [@post, comment], method: :delete %>
  </div>
<% end %>

<h3>Leave a comment</h3>

<%= form_with model: [@post, Comment.new] do |form| %>
  <div>
    <%= form.label :name %>
    <%= form.text_field :name, required: true %>
  </div>

  <div>
    <%= form.label :body, "Comment" %>
    <%= form.textarea :body, required: true %>
  </div>

  <%= form.submit "Post comment" %>
<% end %>
```

## Logging In
Right now **anyone** can delete your posts! Let's fix that.

### Generate authentication
Rails has a login system built in:

```
$ bin/rails generate authentication
$ bin/rails db:migrate
```

The generator adds the `bcrypt` gem and runs `bundle install`; wait for it to finish before continuing.

### Make your account
The generator does not make a sign up page, which is good for us: only you should be able to write posts. Make your account in the console:

```
$ bin/rails console
```

```ruby
User.create!(email_address: "you@example.com", password: "choose-a-long-password")
exit
```

Use your own email and a long, unique password in place of the example values. Restart your server (`Ctrl + C`, then `bin/rails server`).

The generated login page also has a "Forgot password?" link. Local email delivery is not configured in this guide, so password reset emails will not be delivered until you set up a mailer.

### Let readers in
Every page now needs a login, so we have to say which ones are public.

In `app/controllers/posts_controller.rb`, add this as the first line inside the class:

```ruby
allow_unauthenticated_access only: %i[index show]
```

In `app/controllers/comments_controller.rb`, add:

```ruby
allow_unauthenticated_access only: :create
```

### Hide the admin buttons
Readers should not see buttons they can't use.

In `app/views/posts/index.html.erb`, replace the "New post" link with:

```erb
<% if authenticated? %>
  <%= link_to "New post", new_post_path %>
<% end %>
```

In `app/views/posts/show.html.erb`, wrap the "Edit" link and "Delete" button near the top:

```erb
<% if authenticated? %>
  <%= link_to "Edit", edit_post_path(@post) %>
  <%= button_to "Delete", @post, method: :delete,
        form: { data: { turbo_confirm: "Are you sure?" } } %>
<% end %>
```

Then wrap the "Delete comment" button in the comments block you added earlier:

```erb
<% if authenticated? %>
  <%= button_to "Delete comment", [@post, comment], method: :delete %>
<% end %>
```

### Log in and out
In `app/views/layouts/application.html.erb`, add this just above `<main>`:

```erb
<nav>
  <%= link_to "Home", root_path %>

  <% if authenticated? %>
    <%= button_to "Log out", session_path, method: :delete %>
  <% else %>
    <%= link_to "Log in", new_session_path %>
  <% end %>
</nav>
```

Test it: log out and check that you can read posts and comment, but not edit or delete.

## Make it Pretty

### Add some style
Open `app/assets/stylesheets/application.css` and add:

```css
body {
  font-family: system-ui, sans-serif;
  max-width: 700px;
  margin: 0 auto;
  padding: 20px;
  line-height: 1.6;
}

nav {
  display: flex;
  justify-content: space-between;
  border-bottom: 1px solid #ddd;
  padding-bottom: 10px;
}

article, .comment {
  border-bottom: 1px solid #eee;
  padding: 10px 0;
}

input[type="text"], input[type="email"], input[type="password"], textarea {
  display: block;
  width: 100%;
  box-sizing: border-box;
  padding: 8px;
  margin-bottom: 12px;
}

.notice { color: green; }
.alert { color: crimson; }
```

Now change the colours and fonts to make it yours!

## Make it Your Own
Remember: time gets deflated unless you add your own features!

### Feature ideas
- **About page**: a page all about you
- **Search**: find posts by title
- **Tags**: group posts by topic
- **Rich text**: bold, links and images with Action Text (`bin/rails action_text:install`)
- **Cover images**: upload a picture for each post with Active Storage
- **Dark mode**: using CSS `prefers-color-scheme`
- **Reading time**: show "3 min read" on each post

### Save it to GitHub
Rails already set up Git for you. If this is your first commit on this machine, set your Git identity once:

```
$ git config --global user.name "Your Name"
$ git config --global user.email "you@example.com"
```

Make an empty repository on [GitHub](https://github.com/new), then run (swap in your username and repository name):

```
$ git add .
$ git commit -m "Make my blog"
$ git branch -M main
$ git remote add origin https://github.com/YOUR-USERNAME/blog.git
$ git push -u origin main
```

Keep `config/master.key` secret. Rails' `.gitignore` already excludes it, so do not force-add it.

GitHub will ask you to sign in. It does not accept your account password here, so use a [personal access token](https://github.com/settings/tokens) or the [GitHub CLI](https://cli.github.com).

### You did it!
You made a blog with posts, comments and a login. When you are ready to put it online, have a look at [Kamal](https://kamal-deploy.org), which comes with Rails, or a hosting service that supports Rails.
