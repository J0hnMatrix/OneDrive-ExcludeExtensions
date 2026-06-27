# OneDrive Auto-Exclude Extensions

Un script PowerShell léger et universel permettant d'automatiser l'exclusion d'extensions ou de motifs de fichiers spécifiques dans **Microsoft OneDrive** (Grand Public). 

Ce script est particulièrement utile pour les joueurs (Gamers) et les passionnés de *Homelab* afin d'empêcher OneDrive de synchroniser inutilement des gigaoctets de caches shader (ex: Call of Duty, moteurs de jeux) ou des fichiers temporaires volatils sur plusieurs ordinateurs.

## 📌 Pourquoi ce script ?

Depuis les récentes mises à jour de OneDrive, la clé de registre historique `EnableODIgnoreListFromGPO` ne fonctionne plus pour les comptes personnels. OneDrive s'appuie désormais sur un fichier de configuration local (`odignore.txt`) couplé à un index binaire en mémoire. 

Modifier ce fichier texte à froid ne suffit pas car OneDrive écrase les modifications avec son cache. Ce script résout le problème en automatisant proprement l'injection et la prise en compte immédiate des règles à chaud.

## ⚙️ Fonctionnalités

- **Gestion modulaire :** Les extensions à exclure sont lues depuis un fichier texte externe (`extensions.txt`), aucune modification du code n'est nécessaire.
- **Détection universelle :** Détecte automatiquement le chemin d'exécution de `OneDrive.exe`, qu'il soit installé dans le profil utilisateur (`AppData`) ou au niveau système (`Program Files`).
- **Prise en compte à chaud :** Envoie un signal de fermeture propre (`/shutdown`) à OneDrive et le relance en arrière-plan afin de forcer le moteur de synchronisation à indexer les nouvelles règles sans réanalyser tout le disque dur (évite le lourd `/reset`).
- **Sécurisé :** Intègre des vérifications strictes (présence du fichier de configuration, détection de fichier vide ou de processus bloqué).

## 🚀 Utilisation

### 1. Préparer la liste des exclusions
Créez un fichier nommé `extensions.txt` dans le même dossier que le script PowerShell. Ajoutez-y les motifs ou extensions à ignorer (un motif par ligne). 

Exemple de contenu pour `extensions.txt` :
```text
# Caches Shader & Fichiers Call of Duty
*.cdb
keybinds.cod24.kb
s.1.0.cod24.*
g.cod24*
g.1.0*

# Caches Shader Final Fantasy VII Remake, Rebirth
*.ushaderprecache
