# Build your first Rails app

Take an idea from an empty folder to a running app, one short chapter at a time.

#-- Setup --#

### Step 1 · Install Ruby and Rails

Check that Ruby 4 is available, then install Rails from your terminal.

```bash
ruby --version
gem install rails
```

> Rails 8.1 needs Ruby 4.0 or newer.

### Step 2 · Create the app

Generate a fresh Rails project with the database you want to use.

```bash
bin/rails new hack-on-track --database=postgresql
cd hack-on-track
```

You will run every later command from inside this folder.

### Step 3 · Start the server

Boot the app and open `localhost:3000` to make sure everything is wired up.

```bash
bin/dev
```

> Keep this terminal tab running while you build.

#-- Routes & controllers --#

### Step 4 · Add a route

Routes map a URL to a controller action. Edit `config/routes.rb` so the homepage points at a welcome page.

```ruby
Rails.application.routes.draw do
  get "welcome", to: "welcome#index"
  root "welcome#index"
end
```

> The route named `welcome` becomes the `welcome_path` helper.

### Step 5 · Generate a controller

Let Rails create the controller and its matching view, wired to the action from your route.

```bash
bin/rails generate controller Welcome index
```

This creates `app/controllers/welcome_controller.rb` and `app/views/welcome/index.html.erb`.

### Step 6 · Return a response

Open the generated view and add some HTML. Rails sends it back for both `/` and `/welcome`.

```erb
<h1>Welcome to Hack On Track</h1>
<p>Your first Rails page is live.</p>
```

> The controller action `index` renders this template automatically.

#-- Views --#

### Step 7 · Build the welcome page

Edit the page template and add a heading, a welcome message, and a link.

```erb
<h1>Welcome to Hack On Track</h1>
<p>Build your first Rails app.</p>
<%= link_to "Projects", projects_path %>
```

`link_to` outputs a real anchor tag for the projects route.

### Step 8 · Share a layout

A layout wraps every view with common HTML. Update the application layout once and every page inherits it.

```erb
<body>
  <%= render "shared/header" %>
  <main><%= yield %></main>
</body>
```

`yield` is where the individual page template appears.

### Step 9 · Style the app

Add CSS in `app/assets/stylesheets`. Rails includes it automatically for every page.

```css
body {
  background: #080c26;
  color: #f6f8ff;
  font-family: sans-serif;
}
```

> Keep shared colours in CSS variables so the theme is easy to change.

#-- Models & database --#

### Step 10 · Create a model

Scaffold a `Project` model with a name and a description.

```bash
bin/rails generate model Project name:string description:text
```

The generator writes a migration and `app/models/project.rb`.

### Step 11 · Run the migration

Migrations update your database schema. Run the pending one to create the projects table.

```bash
bin/rails db:migrate
```

Check `db/schema.rb` to see the new table.

### Step 12 · Query records

Open the Rails console and save your first project record.

```bash
bin/rails console
Project.create!(name: "My first app")
```

Try `Project.count` and `Project.last` to confirm it saved.

#-- Ship it --#

### Step 13 · Log your time

Commit your work, then check your time is tracked in Hackatime.

```bash
git add .
git commit -m "Build my first Rails app"
```

> Only time tracked in a Hackatime project counts toward tickets.

### Step 14 · Submit for review

Head to your project page, add a screenshot, and ship it. A reviewer checks your build and awards tickets.

- Working app and repo link
- Screenshot uploaded
- Hackatime project linked

You can keep editing after you ship, then submit again.
