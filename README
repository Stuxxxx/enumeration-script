# 🔍 Script d'Énumération Web Interactif

Ce script Bash est un wrapper interactif et intelligent pour **Gobuster** et **ffuf**. Il est conçu pour simplifier et automatiser la phase d'énumération web lors de CTF (Hack The Box, TryHackMe) ou de tests d'intrusion. Il gère automatiquement la syntaxe des commandes, la sélection des wordlists **SecLists**, et permet d'ajuster les performances pour éviter les timeouts sur les serveurs instables.

## ✨ Fonctionnalités

* **🕵️‍♂️ Détection automatique :** Utilise `gobuster` par défaut, et bascule automatiquement sur `ffuf` si Gobuster n'est pas installé.
* **📂 Modes de Scan :**
  * **Répertoires** (Directory Brute-forcing via `dir`).
  * **Sous-domaines** (Virtual Host Discovery via `vhost` / DNS).
* **📚 Intégration SecLists :** Menu interactif pour sélectionner rapidement les meilleures wordlists (Common, Raft, Top 1M...) sans avoir à taper les chemins complets.
* **🚀 Performance & Stabilité :**
  * Configuration interactive du nombre de **Threads** et du **Timeout**.
  * Correction automatique du format de temps (ex: convertit une entrée `10` en `10s`).
* **🛡️ Robustesse :** Gère les spécificités des outils (ex: désactive les filtres de codes de statut pour le mode VHOST de Gobuster pour éviter les erreurs).
* **💾 Rapport Automatique :** Les résultats sont sauvegardés dans des fichiers proprement nommés et horodatés.

## 📋 Prérequis

Ce script fonctionne sur n'importe quelle distribution Linux (Debian, Kali, Ubuntu) et est optimisé pour **WSL (Windows Subsystem for Linux)**.

### 1. Installer les outils

Vous devez avoir au moins l'un des deux outils installés :

```bash
# Pour Debian/Ubuntu/Kali/WSL
sudo apt update
sudo apt install gobuster -y
# ou
sudo apt install ffuf -y
```

### 2. Installer SecLists

Le script est configuré pour chercher SecLists dans votre dossier personnel par défaut (`~/SecLists-master`).

```bash
# Dans votre dossier personnel (home)
cd ~
git clone https://github.com/danielmiessler/SecLists.git SecLists-master
```

## 🚀 Installation

1. Téléchargez le script ou créez un fichier nommé `enum.sh` :

```bash
nano enum.sh
```

2. Collez le code source du script dedans.

3. Rendez le script exécutable :

```bash
chmod +x enum.sh
```

## 🎮 Utilisation

Lancez simplement le script dans votre terminal :

```bash
./enum.sh
```

### Étapes de l'assistant :

1. **URL Cible :** Entrez l'URL complète (ex: `http://target.htb`).
2. **Chemin SecLists :** Appuyez sur Entrée pour utiliser le chemin par défaut (`$HOME/SecLists-master`) ou spécifiez votre propre chemin.
3. **Performance :**
   - **Threads :** 20 par défaut. **Conseil :** Si le serveur plante ou renvoie des erreurs, baissez à 10.
   - **Timeout :** 10s par défaut. **Conseil :** Augmentez à 20s pour les serveurs lents.
4. **Type de Scan :** Choisissez `1` pour chercher des dossiers/fichiers ou `2` pour des sous-domaines.
5. **Wordlist :** Sélectionnez une liste dans le menu numéroté (les chemins sont gérés automatiquement).

## 📂 Résultats

Les fichiers de sortie sont générés dans le dossier courant avec la nomenclature suivante :

```
scan_[type]_[domaine]_[date_heure].txt
```

**Exemple :**
```
scan_dir_monitorsfour_htb_20231209_1030.txt
```

## 🐛 Résolution de problèmes courants

### Erreur : `context deadline exceeded` (Timeout)

Cela signifie que le serveur cible ne répond pas assez vite à vos requêtes.

**Solution :** Relancez le script, réduisez les threads à 10 et augmentez le timeout à 20s ou 30s.

### Erreur : Fichier introuvable lors du choix de la wordlist

- Vérifiez que vous avez bien cloné le dépôt SecLists.
- Assurez-vous que le dossier s'appelle bien `SecLists-master` ou indiquez le bon chemin lors de l'étape 2.

## ⚠️ Avertissement Légal

Ce script est conçu uniquement à des fins éducatives et pour l'administration système légitime, les tests d'intrusion autorisés ou les challenges CTF. L'auteur n'est pas responsable de toute utilisation abusive ou illégale.
