# Procedure de reponse a incident - Labo IDS Suricata

Ce document decrit la conduite a tenir par un analyste quand une alerte
Suricata se declenche, dans le cadre du labo (Kali -> FortiGate -> Ubuntu/Suricata).

## 1. Alerte : scan de ports SYN suspect (sid 1000003)

**Ce que ca veut dire** : une source a envoye au moins 15 paquets SYN en 5
secondes vers la machine protegee. C'est le signe d'un scan de ports
(reconnaissance), souvent la premiere etape avant une attaque ciblee.
Technique MITRE ATT&CK : T1046 - Network Service Discovery.

**Etapes de l'analyste**

1. **Confirmer l'alerte** : ouvrir EveBox, verifier l'IP source, l'IP de
   destination et le nombre de ports touches (onglet detail de l'alerte).
2. **Qualifier la source** : l'IP source est-elle connue (poste d'un
   collegue, outil d'audit planifie) ou inconnue ? Verifier dans
   l'inventaire du reseau.
3. **Verifier l'impact** : le scan a-t-il trouve un port ouvert
   interessant (22, 80, 443, 3389) ? Consulter les logs du serveur cible
   pour une connexion suivant le scan.
4. **Decision** :
   - Si la source est legitime (test planifie) : fermer l'alerte comme
     faux positif, documenter l'exception.
   - Si la source est inconnue ou suspecte : bloquer l'IP source sur le
     FortiGate (regle de pare-feu deny en priorite sur l'interface
     d'entree), et surveiller si d'autres alertes suivent depuis la
     meme source.
5. **Tracer** : consigner l'heure, l'IP, l'action prise et le resultat
   dans le journal d'incidents.

## 2. Alerte : brute force SSH suspect (sid 1000004)

**Ce que ca veut dire** : au moins 5 tentatives de connexion TCP vers le
port 22 en 30 secondes depuis une meme source. Technique MITRE ATT&CK :
T1110 - Brute Force.

**Etapes de l'analyste**

1. **Confirmer l'alerte** dans EveBox : IP source, nombre de tentatives,
   fenetre de temps.
2. **Verifier les journaux d'authentification** sur la machine ciblee
   (`sudo grep sshd /var/log/auth.log` ou `journalctl -u ssh`) :
   combien d'echecs, quels noms d'utilisateur ont ete essayes, et
   surtout, y a-t-il eu une connexion reussie apres les echecs ?
3. **Decision** :
   - Si aucune connexion n'a reussi : bloquer l'IP source sur le
     FortiGate, et envisager de limiter SSH a une liste d'adresses
     autorisees (regle de pare-feu dediee).
   - Si une connexion a reussi apres les tentatives : traiter comme une
     compromission possible. Isoler la machine (couper son acces reseau
     via le FortiGate), changer les mots de passe concernes, et
     examiner l'historique des commandes de la session ouverte.
4. **Renforcement** : recommander l'authentification par cle SSH plutot
   que par mot de passe, et desactiver la connexion root a distance.
5. **Tracer** : consigner l'incident, les comptes cibles, l'action prise.

## 3. Principe general

Dans ce labo, le FortiGate et Suricata jouent des roles complementaires :
Suricata detecte et alerte (il ne bloque pas lui-meme, en mode IDS), le
FortiGate filtre le trafic. La reponse a un incident reel combine donc
toujours : confirmer l'alerte, qualifier la source, decider d'une action
de blocage sur le pare-feu si necessaire, puis tracer l'incident pour
analyse ulterieure.
