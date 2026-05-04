# The Student Society - SOA Management System 🎓

Ce projet est une application de gestion académique basée sur une architecture **SOA (Service Oriented Architecture)** utilisant des Web Services SOAP. Elle permet de gérer les inscriptions, les frais de scolarité et les résultats académiques des étudiants.

## 🚀 Technologies utilisées
- **Backend** : Java JAX-WS (Web Service SOAP)
- **Frontend** : JSP / Servlets (Architecture MVC)
- **Base de données** : MySQL (via XAMPP)
- **Design** : CSS3 (Apple/iOS Aesthetic)
- **Sécurité** : Hachage SHA-256 et validation AJAX

---

## 📡 Flux de Communication : Exemple "Ajout d'un Étudiant"

Voici comment les données circulent entre les fichiers lorsqu'un administrateur ajoute un nouvel étudiant :

### 1. Vue (Frontend) - `add-student.jsp`
L'administrateur remplit le formulaire. Avant même la soumission, un script **AJAX (Fetch API)** appelle le Servlet pour vérifier l'unicité du CIN et de l'Email via le Web Service.
- **Action** : L'utilisateur clique sur "Enregistrer".

### 2. Contrôleur (Web) - `StudentServlet.java`
Le Servlet reçoit la requête HTTP POST. Il extrait les paramètres (nom, prénom, filière, etc.) et crée un objet Java `Student`.
- **Communication** : Il appelle la méthode `service.addStudent(student)`.

### 3. Proxy SOAP (Pont) - `StudentService.java` (Client)
Ce fichier fait le lien avec le serveur distant. Il transforme l'objet Java en message **XML (SOAP Envelope)**.
- **Protocole** : Le message est envoyé via HTTP vers le WSDL du serveur.

### 4. Web Service (Serveur) - `StudentService.java` (WS)
Le serveur GlassFish reçoit le XML. Il vérifie une dernière fois les doublons et exécute la requête SQL.
- **Persistance** : `INSERT INTO students (...)` via JDBC.

### 5. Retour d'information
Le serveur renvoie un `Boolean` (true/false) sous forme XML. Le client le réceptionne, le transforme en Java, et le Servlet redirige l'utilisateur vers le `dashboard.jsp` avec un message de succès.

---

## 🛠️ Installation rapide

1.  **Base de données** : Importez le script SQL fourni dans `student_db`.
2.  **Serveur** : Déployez le projet `StudentPro-WS` sur GlassFish.
3.  **Client** : Déployez le projet `StudentPro-Web`.
4.  **Accès** : Connectez-vous sur `http://localhost:8080/StudentPro-Web/login.jsp`.

---

## 📸 Aperçu des fonctionnalités
- **Dashboard interactif** : Visualisation des statistiques (nombre d'étudiants, taux de paiement).
- **Gestion des Notes** : Calcul automatique de la moyenne générale par module.
- **Sécurité Avancée** : Protection des routes par session et validation AJAX des doublons.

---
*Développé dans le cadre de la formation à l'IGA.*
