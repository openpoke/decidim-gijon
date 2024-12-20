# decidim_gijon

Free Open-Source participatory democracy, citizen participation and open government for cities and organizations

This is the open-source repository for decidim_gijon, based on [Decidim](https://github.com/decidim/decidim).

## Setting up the application

You will need to do some steps before having the app working properly once you have deployed it:

1. Create a System Admin user: `bin/rails decidim_system:create_admin`
1. Visit `<your app url>/system` and login with your system admin credentials
1. Create a new organization. Check the locales you want to use for that organization, and select a default locale.
1. Set the correct default host for the organization, otherwise the app will not work properly. Note that you need to include any subdomain you might be using.
1. Fill the rest of the form and submit it.

You are good to go!

## Overrides applied

- [x] The module [Group Registrations](decidim-group_registrations/). Allows to register a group directly on the sign up page.
- [x] Extra fields for the user registration/account (Name, Surname, Gender, Birthdate, DNI). Data save into `extended_data`.
- [x] Allows the user to hide their public profile

## Running tests

For the main application:

```
bundle exec rspec spec
```

For the group_registration sub-module:

```
bundle exec rspec decidim-group_registrations
```

## Build the docker container:

```
docker build .
```


## Credits

Developed & fixed by [Pokecode](https://pokecode.net). Specialists in [Decidim](https://github.com/decidim/decidim).