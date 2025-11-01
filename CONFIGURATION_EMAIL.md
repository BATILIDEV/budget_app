# Configuration de l'envoi d'emails

## Configuration requise

L'application utilise Action Mailer pour envoyer les budgets par email en format PDF ou Excel. Vous devez configurer un serveur SMTP pour que cette fonctionnalité fonctionne.

## Étapes de configuration

### 1. Créer le fichier .env

```bash
cp .env.example .env
```

### 2. Configurer vos identifiants SMTP

Éditez le fichier `.env` avec vos informations SMTP.

### Option A : Utiliser Gmail (Recommandé pour le développement)

1. Activez la validation en deux étapes sur votre compte Google
2. Générez un "Mot de passe d'application" :
   - Allez dans [Sécurité du compte Google](https://myaccount.google.com/security)
   - Sélectionnez "Validation en deux étapes"
   - En bas de la page, cliquez sur "Mots de passe des applications"
   - Sélectionnez "Autre" et nommez-le "Budget App"
   - Copiez le mot de passe généré (16 caractères)

3. Configurez votre `.env` :
```env
SMTP_ADDRESS=smtp.gmail.com
SMTP_PORT=587
SMTP_DOMAIN=gmail.com
SMTP_USERNAME=votre-email@gmail.com
SMTP_PASSWORD=le-mot-de-passe-application-généré
APP_HOST=localhost
```

### Option B : Utiliser SendGrid (Recommandé pour la production)

1. Créez un compte sur [SendGrid](https://sendgrid.com/)
2. Générez une clé API dans Settings > API Keys
3. Configurez votre `.env` :
```env
SMTP_ADDRESS=smtp.sendgrid.net
SMTP_PORT=587
SMTP_DOMAIN=votre-domaine.com
SMTP_USERNAME=apikey
SMTP_PASSWORD=votre-clé-api-sendgrid
APP_HOST=votre-domaine.com
```

### Option C : Utiliser Mailgun

1. Créez un compte sur [Mailgun](https://www.mailgun.com/)
2. Vérifiez votre domaine ou utilisez le sandbox domain
3. Récupérez vos identifiants SMTP dans Settings > Domains
4. Configurez votre `.env` :
```env
SMTP_ADDRESS=smtp.mailgun.org
SMTP_PORT=587
SMTP_DOMAIN=votre-domaine.com
SMTP_USERNAME=postmaster@votre-domaine.mailgun.org
SMTP_PASSWORD=votre-mot-de-passe-mailgun
APP_HOST=votre-domaine.com
```

### Option D : Utiliser AWS SES

1. Configurez Amazon SES dans votre console AWS
2. Vérifiez votre domaine et/ou votre email
3. Créez des identifiants SMTP dans SES Console
4. Configurez votre `.env` :
```env
SMTP_ADDRESS=email-smtp.eu-west-1.amazonaws.com
SMTP_PORT=587
SMTP_DOMAIN=votre-domaine.com
SMTP_USERNAME=votre-access-key-id
SMTP_PASSWORD=votre-secret-access-key
APP_HOST=votre-domaine.com
```

## Installation de la gem dotenv (si nécessaire)

Si vous utilisez un fichier `.env`, installez la gem dotenv :

```bash
# Ajoutez à votre Gemfile
gem 'dotenv-rails', groups: [:development, :test]

# Puis installez
bundle install
```

## Test de la configuration

1. Redémarrez votre serveur Rails après avoir configuré le `.env`
2. Accédez à un budget mensuel
3. Cliquez sur "📧 Envoyer PDF" ou "📧 Envoyer Excel"
4. Entrez votre adresse email
5. Vérifiez votre boîte de réception

## Résolution de problèmes

### Erreur : "Authentication failed"
- Vérifiez vos identifiants SMTP
- Pour Gmail, assurez-vous d'utiliser un mot de passe d'application et non votre mot de passe principal

### Erreur : "Connection timeout"
- Vérifiez votre connexion Internet
- Certains FAI bloquent le port 587, essayez le port 465 avec `ssl: true`

### Emails non reçus
- Vérifiez vos spams/courrier indésirable
- Vérifiez que votre adresse email d'expéditeur est vérifiée (pour SendGrid, Mailgun, AWS SES)

### Erreur en développement
- Les emails sont envoyés mais peuvent prendre quelques secondes
- Vérifiez les logs Rails : `tail -f log/development.log`

## Configuration en production

Pour la production, utilisez des variables d'environnement plutôt qu'un fichier `.env` :

### Heroku
```bash
heroku config:set SMTP_ADDRESS=smtp.sendgrid.net
heroku config:set SMTP_PORT=587
heroku config:set SMTP_USERNAME=apikey
heroku config:set SMTP_PASSWORD=votre-clé-api
heroku config:set APP_HOST=votre-app.herokuapp.com
```

### Docker
Ajoutez les variables dans votre `docker-compose.yml` ou utilisez un fichier `.env`

### Autres plateformes
Consultez la documentation de votre hébergeur pour configurer les variables d'environnement.

## Sécurité

- ⚠️ Ne commitez JAMAIS votre fichier `.env` dans Git
- Le fichier `.env` est automatiquement ignoré par le `.gitignore`
- Utilisez toujours des mots de passe d'application dédiés, jamais vos mots de passe principaux
- En production, stockez les credentials de manière sécurisée (Rails credentials, variables d'environnement)
