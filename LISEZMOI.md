# Projet de depart : jeu d'exploration (Godot 4)

Projet de depart du projet de fin de semestre 'Design et programmation'.
Il contient un jeu d'exemple complet et jouable : une carte, trois lieux, trois personnages, un minijeu modele (le Tri) et des dialogues.
Votre travail : remplacer l'exemple par votre propre histoire, vos lieux, vos minijeux et votre habillage.

## Demarrage

1. Installer **Godot 4.3 ou plus recent** (version standard, sans .NET) : https://godotengine.org/download
2. Dans le gestionnaire de projets : **Importer**, puis choisir le fichier `project.godot`.
3. Lancer le jeu avec **F5**. Lancer la scene ouverte seule avec **F6**.

Si Godot propose de convertir le projet vers une version plus recente, acceptez.

## Touches

| Action | Touches |
|---|---|
| Se deplacer | Fleches ou ZQSD |
| Parler, agir, passer un dialogue | E, Espace ou Entree |
| Minijeu Tri | Fleche gauche / droite (ou Q / D) |

## Organisation des dossiers

| Dossier ou fichier | Role |
|---|---|
| `scenes/carte.tscn` | Lieu central : relie les trois lieux |
| `scenes/lieu_1_marche.tscn` et suivants | Un lieu = un ecran fixe de 1280 x 720 |
| `scenes/joueur.tscn`, `pnj.tscn`, `sortie.tscn`, `borne.tscn` | Briques a instancier dans les lieux |
| `scenes/minijeux/` | Un minijeu = une scene autonome |
| `scripts/` | Le code (voir ci-dessous) |
| `dialogues/dialogues.json` | Tous les textes des dialogues |

## Les briques de code

| Script | Role |
|---|---|
| `game_state.gd` (autoload GameState) | Memoire du jeu : drapeaux, objets, resultats des minijeux, touches |
| `dialogue.gd` (autoload Dialogue) | Boite de dialogue, lecture de `dialogues.json` |
| `transition.gd` (autoload Transition) | Changement de scene avec fondu |
| `lieu.gd` | Script commun a tous les lieux (murs, arrivee, minijeu, barre d'information) |
| `joueur.gd` | Deplacement et interaction |
| `interactif.gd`, `pnj.gd` | Objets et personnages avec lesquels on interagit |
| `sortie.gd` | Passage vers un autre lieu, eventuellement verrouille |
| `minijeu.gd` | Classe de base des minijeux |
| `minijeu_tri.gd` | Minijeu modele |

## Recettes

### Ajouter un lieu

1. Dupliquer `lieu_2_riviere.tscn` et renommer le fichier.
2. Dans l'Inspecteur de la racine, regler `nom_lieu` (unique), `titre`, `couleur_fond`, `dialogue_arrivee`, `minijeu_nom` (unique).
3. Ajouter une `Sortie` sur la carte (dupliquer `SortieRiviere`) et indiquer la nouvelle scene dans `destination`.
4. Ajouter un repere `Marker2D` sur la carte (par exemple `DepuisNouveauLieu`) et le nommer dans le `point_arrivee` de la sortie 'Retour' du nouveau lieu.

### Ajouter un personnage

1. Instancier `pnj.tscn` dans le lieu (glisser la scene dans l'arbre).
2. Renseigner `nom_affiche`, `dialogue_id` et, si besoin, `dialogue_apres` avec `drapeau_apres`.
3. Ecrire le dialogue dans `dialogues.json`.

### Ecrire un dialogue

```json
"mon_dialogue": {
  "nom": "Rado",
  "lignes": ["Premiere replique.", "Deuxieme replique."],
  "pose_drapeau": "a_parle_a_rado",
  "donne_objet": "Cle de bois"
}
```

Les cles `pose_drapeau` et `donne_objet` sont facultatives. Attention aux virgules : une virgule oubliee rend tout le fichier invalide (Godot affiche alors une erreur au lancement).

### Creer un minijeu

1. Creer une scene dont la racine est un `Node2D` et lui attacher un script qui commence par `extends Minijeu`.
2. Quand la partie est finie, appeler `terminer(reussi, score)`. Tout le reste (resultat, ecran de fin, retour au lieu) est gere par la classe de base.
3. Dans le lieu, renseigner `minijeu_scene` (fichier de la scene) et `minijeu_nom` (nom unique).
4. Pour tester le minijeu seul, ouvrir sa scene et appuyer sur **F6**.

Les projets de depart des genres (Esquive, Clicker, Runner) peuvent servir de modeles : il suffit d'y ajouter l'appel a `terminer(...)`.

### Verrouiller un passage

Sur une `Sortie`, renseigner `drapeau_requis`. Un minijeu reussi pose automatiquement le drapeau `minijeu_<nom>_reussi` (par exemple `minijeu_tri_marche_reussi`).

## Conventions de travail en equipe

- Une scene a un seul proprietaire a la fois.
- Un commit par tache terminee, avec un message clair ('Ajout du dialogue de Soa').
- Une version jouable a la fin de chaque seance.
- Ne pas renommer ni deplacer un fichier sans prevenir l'equipe : les chemins `res://...` sont utilises dans les scenes.
- Le dossier `.godot/` n'est jamais versionne (deja exclu par `.gitignore`).

## Pistes pour aller plus loin

- Remplacer les dessins (`_draw`) par des sprites : `Sprite2D` ou `AnimatedSprite2D`.
- Ajouter un ecran titre et un ecran de fin (le drapeau `fin_jeu` est pose a la fin de l'exemple).
- Completer `retour_succes()` et `retour_echec()` dans les minijeux (tweens, sons, particules).
- Ajouter de la musique et des sons de pas, d'interaction et de transition.
- Passer a une camera qui suit le joueur dans un lieu plus grand (noeud `Camera2D`).
