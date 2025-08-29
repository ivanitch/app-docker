# Application in Docker

`dev | prod` environments



```bash
cp .env.example .env
 
cp .docker/nginx/conf.d/examples/local.conf .docker/nginx/conf.d/local.conf

# cp docker/nginx/conf.d/examples/prod.conf docker/nginx/conf.d/prod.conf
```




```bash
# mkdir -p .docker/{nginx,php-fpm,mariadb}/conf.d public
# make build
# make up
```