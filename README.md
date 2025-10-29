# Argotly: Building an Everyday Language Network

Amrita Pal (ap4312)

Tony Tian (jt3640)

Eesha Barua (eb3649)

Karina Nirmal (kkn2118)

## Instructions for running and testing product locally

Confirm you have Ruby 3.4.1

```
ruby -v
```

If you don't have this ruby version, follow the ruby documentation to install: https://www.ruby-lang.org/en/documentation/installation/

Clone the Argotly repo:

```
git clone https://github.com/amritaismypal/Argotly.git
```

cd into the directory containing the cloned repo

Install necessary dependencies:

```
bundle install
```

Set up the databases:

```
rails db:drop
rails db:create
rails db:migrate
rails db:seed 
```
