#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Script de génération du rapport de conception - Harmony Studio
"""

from docx import Document
from docx.shared import Inches, Pt, Cm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_LINE_SPACING
from docx.enum.style import WD_STYLE_TYPE
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml.ns import qn
from docx.oxml import OxmlElement
from datetime import datetime

def set_cell_shading(cell, color):
    """Définir la couleur de fond d'une cellule"""
    shading_elm = OxmlElement('w:shd')
    shading_elm.set(qn('w:fill'), color)
    cell._tc.get_or_add_tcPr().append(shading_elm)

def add_page_break(doc):
    """Ajouter un saut de page"""
    doc.add_page_break()

def create_title_page(doc):
    """Créer la page de garde"""
    # Espacement supérieur
    for _ in range(3):
        doc.add_paragraph()

    # Logo/Institution
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = p.add_run("RAPPORT DE PROJET")
    run.bold = True
    run.font.size = Pt(14)
    run.font.color.rgb = RGBColor(0x25, 0x63, 0xEB)

    doc.add_paragraph()

    # Titre principal
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = p.add_run("HARMONY STUDIO")
    run.bold = True
    run.font.size = Pt(36)
    run.font.color.rgb = RGBColor(0x1E, 0x40, 0xAF)

    # Sous-titre
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = p.add_run("Application de Collecte et d'Annotation\nde Données Gestuelles")
    run.font.size = Pt(18)
    run.font.color.rgb = RGBColor(0x64, 0x74, 0x8B)

    doc.add_paragraph()
    doc.add_paragraph()

    # Ligne décorative
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = p.add_run("━" * 40)
    run.font.color.rgb = RGBColor(0x25, 0x63, 0xEB)

    doc.add_paragraph()

    # Description
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = p.add_run("Rapport de Conception et d'Implémentation")
    run.font.size = Pt(14)
    run.italic = True

    # Espacement
    for _ in range(6):
        doc.add_paragraph()

    # Informations projet
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = p.add_run("Technologie : Flutter / Dart")
    run.font.size = Pt(12)

    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = p.add_run("Plateforme : Multi-plateforme (Android, iOS, Web, Desktop)")
    run.font.size = Pt(12)

    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = p.add_run(f"Date : {datetime.now().strftime('%d %B %Y')}")
    run.font.size = Pt(12)

    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = p.add_run("Version : 1.0.0")
    run.font.size = Pt(12)

def add_toc_placeholder(doc):
    """Ajouter un espace pour la table des matières"""
    doc.add_heading("Table des Matières", level=1)

    toc_items = [
        ("1.", "Introduction", "4"),
        ("   1.1", "Contexte du projet", "4"),
        ("   1.2", "Objectifs", "4"),
        ("   1.3", "Périmètre du projet", "5"),
        ("2.", "Analyse des Besoins", "6"),
        ("   2.1", "Besoins fonctionnels", "6"),
        ("   2.2", "Besoins non fonctionnels", "7"),
        ("   2.3", "Acteurs du système", "8"),
        ("3.", "Conception", "9"),
        ("   3.1", "Architecture globale", "9"),
        ("   3.2", "Diagramme de cas d'utilisation", "10"),
        ("   3.3", "Diagramme de classes", "12"),
        ("   3.4", "Diagramme de paquetages", "15"),
        ("   3.5", "Diagrammes de séquence", "17"),
        ("   3.6", "Diagramme d'activité", "22"),
        ("   3.7", "Diagramme d'états", "24"),
        ("   3.8", "Modèle de données", "25"),
        ("4.", "Implémentation", "27"),
        ("   4.1", "Technologies utilisées", "27"),
        ("   4.2", "Structure du projet", "28"),
        ("   4.3", "Composants principaux", "30"),
        ("   4.4", "Protocole de communication", "33"),
        ("5.", "Déploiement", "35"),
        ("   5.1", "Architecture de déploiement", "35"),
        ("   5.2", "Prérequis", "36"),
        ("   5.3", "Procédure d'installation", "37"),
        ("6.", "Conclusion et Perspectives", "38"),
        ("", "Annexes", "39"),
    ]

    table = doc.add_table(rows=len(toc_items), cols=3)
    for i, (num, title, page) in enumerate(toc_items):
        row = table.rows[i]
        row.cells[0].text = num
        row.cells[1].text = title
        row.cells[2].text = page
        row.cells[0].paragraphs[0].runs[0].font.size = Pt(11) if num.startswith("   ") else Pt(12)
        row.cells[1].paragraphs[0].runs[0].font.size = Pt(11) if num.startswith("   ") else Pt(12)
        if not num.startswith("   ") and num:
            row.cells[1].paragraphs[0].runs[0].bold = True

def add_introduction(doc):
    """Ajouter la section Introduction"""
    doc.add_heading("1. Introduction", level=1)

    # 1.1 Contexte
    doc.add_heading("1.1 Contexte du projet", level=2)

    p = doc.add_paragraph()
    p.add_run("Dans un monde où l'interaction homme-machine évolue constamment, la reconnaissance gestuelle représente une avancée majeure pour l'accessibilité et la communication. ").font.size = Pt(11)
    p.add_run("Harmony Studio").bold = True
    p.add_run(" s'inscrit dans cette dynamique en proposant une solution complète de collecte et d'annotation de données gestuelles, particulièrement orientée vers la reconnaissance de la langue des signes.")

    p = doc.add_paragraph()
    p.add_run("Ce projet naît d'un besoin concret : constituer des ensembles de données de qualité pour l'entraînement de modèles d'apprentissage automatique capables de reconnaître les gestes de la langue des signes. L'application permet de capturer les mouvements des mains via des gants équipés de capteurs (ESP32) et de les annoter de manière structurée.")

    # 1.2 Objectifs
    doc.add_heading("1.2 Objectifs", level=2)

    p = doc.add_paragraph()
    p.add_run("Les objectifs principaux de Harmony Studio sont :")

    objectives = [
        "Collecter des données gestuelles en temps réel via des gants connectés équipés de capteurs gyroscopiques, accéléromètres et capteurs de flexion",
        "Visualiser les données captées pour permettre un contrôle qualité immédiat",
        "Annoter les gestes avec des étiquettes (labels) pour constituer des datasets d'entraînement",
        "Stocker les données de manière structurée dans une base de données locale",
        "Exporter les données dans des formats standards (JSON, CSV) pour l'exploitation par des algorithmes de machine learning",
        "Offrir une interface utilisateur intuitive et moderne, accessible sur multiples plateformes"
    ]

    for obj in objectives:
        p = doc.add_paragraph(obj, style='List Bullet')

    # 1.3 Périmètre
    doc.add_heading("1.3 Périmètre du projet", level=2)

    p = doc.add_paragraph()
    p.add_run("Le périmètre de ce projet englobe :")

    # Tableau périmètre
    table = doc.add_table(rows=3, cols=2)
    table.style = 'Table Grid'

    headers = ["Domaine", "Description"]
    row = table.rows[0]
    for i, header in enumerate(headers):
        row.cells[i].text = header
        row.cells[i].paragraphs[0].runs[0].bold = True
        set_cell_shading(row.cells[i], "2563EB")
        row.cells[i].paragraphs[0].runs[0].font.color.rgb = RGBColor(255, 255, 255)

    data = [
        ("Inclus", "Collecte de données gestuelles, visualisation temps réel, annotation, stockage local, export de données, interface multi-plateforme"),
        ("Exclus", "Reconnaissance gestuelle automatique (ML), synchronisation cloud, enregistrement vidéo, authentification utilisateur")
    ]

    for i, (domain, desc) in enumerate(data):
        row = table.rows[i + 1]
        row.cells[0].text = domain
        row.cells[1].text = desc

def add_analysis(doc):
    """Ajouter la section Analyse des besoins"""
    doc.add_heading("2. Analyse des Besoins", level=1)

    # 2.1 Besoins fonctionnels
    doc.add_heading("2.1 Besoins fonctionnels", level=2)

    p = doc.add_paragraph()
    p.add_run("Les besoins fonctionnels identifiés pour Harmony Studio sont organisés en modules :")

    doc.add_heading("2.1.1 Module Connexion", level=3)
    requirements_conn = [
        "RF01 : Le système doit permettre la configuration de l'adresse IP et du port du serveur WebSocket",
        "RF02 : Le système doit afficher l'état de la connexion en temps réel (connecté, en cours, erreur, déconnecté)",
        "RF03 : Le système doit supporter la reconnexion automatique en cas de perte de connexion",
        "RF04 : Le système doit mesurer et afficher la latence de la connexion"
    ]
    for req in requirements_conn:
        doc.add_paragraph(req, style='List Bullet')

    doc.add_heading("2.1.2 Module Visualisation", level=3)
    requirements_viz = [
        "RF05 : Le système doit afficher les données gyroscopiques sous forme de graphiques temps réel",
        "RF06 : Le système doit afficher les données d'accélération sous forme de graphiques temps réel",
        "RF07 : Le système doit afficher les angles d'Euler (yaw, pitch, roll)",
        "RF08 : Le système doit afficher l'état des 5 capteurs de flexion pour chaque main",
        "RF09 : Le système doit distinguer visuellement les données de la main gauche et droite"
    ]
    for req in requirements_viz:
        doc.add_paragraph(req, style='List Bullet')

    doc.add_heading("2.1.3 Module Collection", level=3)
    requirements_coll = [
        "RF10 : Le système doit permettre de démarrer/pauser/arrêter l'enregistrement des données",
        "RF11 : Le système doit permettre de définir un nombre cible d'échantillons",
        "RF12 : Le système doit afficher le compteur d'échantillons collectés",
        "RF13 : Le système doit permettre d'annuler le dernier échantillon enregistré",
        "RF14 : Le système doit permettre d'attribuer un label aux gestes collectés"
    ]
    for req in requirements_coll:
        doc.add_paragraph(req, style='List Bullet')

    doc.add_heading("2.1.4 Module Gestion des données", level=3)
    requirements_data = [
        "RF15 : Le système doit stocker les gestes annotés dans une base de données locale",
        "RF16 : Le système doit afficher des statistiques sur les données collectées",
        "RF17 : Le système doit permettre la recherche de gestes par label",
        "RF18 : Le système doit permettre l'export des données en format JSON",
        "RF19 : Le système doit permettre l'export des données en format CSV",
        "RF20 : Le système doit permettre la suppression de gestes individuels ou par label"
    ]
    for req in requirements_data:
        doc.add_paragraph(req, style='List Bullet')

    # 2.2 Besoins non fonctionnels
    doc.add_heading("2.2 Besoins non fonctionnels", level=2)

    table = doc.add_table(rows=8, cols=3)
    table.style = 'Table Grid'

    headers = ["ID", "Catégorie", "Description"]
    row = table.rows[0]
    for i, header in enumerate(headers):
        row.cells[i].text = header
        row.cells[i].paragraphs[0].runs[0].bold = True
        set_cell_shading(row.cells[i], "2563EB")
        row.cells[i].paragraphs[0].runs[0].font.color.rgb = RGBColor(255, 255, 255)

    nf_requirements = [
        ("RNF01", "Performance", "Le système doit traiter les données avec une latence inférieure à 50ms"),
        ("RNF02", "Performance", "Le système doit supporter un débit de 100+ paquets/seconde"),
        ("RNF03", "Portabilité", "Le système doit fonctionner sur Android, iOS, Web et Desktop"),
        ("RNF04", "Utilisabilité", "L'interface doit être responsive et s'adapter aux différentes tailles d'écran"),
        ("RNF05", "Fiabilité", "Le système doit garantir l'intégrité des données stockées"),
        ("RNF06", "Maintenabilité", "Le code doit suivre les conventions Flutter et être documenté"),
        ("RNF07", "Ergonomie", "L'application doit proposer un thème clair et sombre")
    ]

    for i, (id_, cat, desc) in enumerate(nf_requirements):
        row = table.rows[i + 1]
        row.cells[0].text = id_
        row.cells[1].text = cat
        row.cells[2].text = desc

    # 2.3 Acteurs
    doc.add_heading("2.3 Acteurs du système", level=2)

    p = doc.add_paragraph()
    p.add_run("Le système Harmony Studio interagit avec les acteurs suivants :")

    table = doc.add_table(rows=4, cols=3)
    table.style = 'Table Grid'

    headers = ["Acteur", "Type", "Description"]
    row = table.rows[0]
    for i, header in enumerate(headers):
        row.cells[i].text = header
        row.cells[i].paragraphs[0].runs[0].bold = True
        set_cell_shading(row.cells[i], "2563EB")
        row.cells[i].paragraphs[0].runs[0].font.color.rgb = RGBColor(255, 255, 255)

    actors = [
        ("Chercheur/Annotateur", "Principal", "Utilisateur qui collecte et annote les données gestuelles pour constituer des datasets"),
        ("Gants ESP32", "Secondaire (Système)", "Dispositif matériel qui capture les données des capteurs et les transmet via WebSocket"),
        ("Système de fichiers", "Secondaire (Système)", "Gère le stockage des exports et de la base de données")
    ]

    for i, (actor, type_, desc) in enumerate(actors):
        row = table.rows[i + 1]
        row.cells[0].text = actor
        row.cells[1].text = type_
        row.cells[2].text = desc

def add_conception(doc):
    """Ajouter la section Conception"""
    doc.add_heading("3. Conception", level=1)

    # 3.1 Architecture globale
    doc.add_heading("3.1 Architecture globale", level=2)

    p = doc.add_paragraph()
    p.add_run("Harmony Studio adopte une architecture en couches qui sépare clairement les responsabilités et facilite la maintenance et l'évolution du système. L'architecture suit le pattern ")
    p.add_run("Provider").bold = True
    p.add_run(" pour la gestion d'état, combiné à une couche de services pour la logique métier.")

    doc.add_paragraph()

    # Description des couches
    layers = [
        ("Couche Présentation (UI)", "Composée des écrans (Screens) et widgets Flutter. Elle gère l'affichage et les interactions utilisateur."),
        ("Couche État (Providers)", "Gère l'état réactif de l'application via le pattern ChangeNotifier. Elle fait le lien entre l'UI et les services."),
        ("Couche Services", "Contient la logique métier : communication WebSocket, opérations base de données, export de données."),
        ("Couche Données (Models)", "Définit les structures de données et les transformations (JSON, binaire, base de données).")
    ]

    for layer_name, layer_desc in layers:
        p = doc.add_paragraph()
        p.add_run(f"{layer_name} : ").bold = True
        p.add_run(layer_desc)

    doc.add_paragraph()
    p = doc.add_paragraph()
    p.add_run("[INSÉRER ICI : Diagramme d'architecture en couches - Figure 3.1]").italic = True
    p.add_run().add_break()
    p.add_run("Voir fichier : diagrammes/architecture_couches.mmd").font.color.rgb = RGBColor(0x64, 0x74, 0x8B)

    # 3.2 Cas d'utilisation
    doc.add_heading("3.2 Diagramme de cas d'utilisation", level=2)

    p = doc.add_paragraph()
    p.add_run("Le diagramme de cas d'utilisation ci-dessous présente les interactions entre les acteurs et le système Harmony Studio.")

    doc.add_paragraph()
    p = doc.add_paragraph()
    p.add_run("[INSÉRER ICI : Diagramme de cas d'utilisation - Figure 3.2]").italic = True
    p.add_run().add_break()
    p.add_run("Voir fichier : diagrammes/cas_utilisation.mmd").font.color.rgb = RGBColor(0x64, 0x74, 0x8B)

    doc.add_paragraph()
    doc.add_heading("Description des cas d'utilisation principaux", level=3)

    use_cases = [
        ("UC01 - Se connecter aux gants",
         "Acteur : Chercheur\nPrécondition : Les gants ESP32 sont allumés et le serveur WebSocket est actif\nScénario principal :\n1. L'utilisateur saisit l'adresse IP et le port\n2. L'utilisateur clique sur \"Connecter\"\n3. Le système établit la connexion WebSocket\n4. Le système affiche l'état \"Connecté\"\nExtensions :\n3a. Échec de connexion : le système affiche une erreur et propose de réessayer"),

        ("UC02 - Visualiser les données en temps réel",
         "Acteur : Chercheur\nPrécondition : Connexion établie avec les gants\nScénario principal :\n1. Le système reçoit les données des capteurs\n2. Le système décode les paquets binaires\n3. Le système met à jour les graphiques en temps réel\n4. L'utilisateur observe les mouvements sur les graphiques"),

        ("UC03 - Enregistrer un geste",
         "Acteur : Chercheur\nPrécondition : Connexion établie\nScénario principal :\n1. L'utilisateur définit le nombre d'échantillons cible\n2. L'utilisateur appuie sur le bouton d'enregistrement\n3. Le système capture les données des capteurs\n4. L'utilisateur effectue le geste\n5. L'utilisateur met en pause ou arrête l'enregistrement\n6. Le système crée un échantillon (GestureSample)"),

        ("UC04 - Annoter et sauvegarder",
         "Acteur : Chercheur\nPrécondition : Au moins un échantillon enregistré\nScénario principal :\n1. L'utilisateur arrête la session de collecte\n2. Le système affiche la boîte de dialogue de sauvegarde\n3. L'utilisateur saisit le label du geste\n4. L'utilisateur confirme la sauvegarde\n5. Le système persiste les données en base"),

        ("UC05 - Exporter les données",
         "Acteur : Chercheur\nPrécondition : Données présentes en base\nScénario principal :\n1. L'utilisateur accède au tableau de bord\n2. L'utilisateur sélectionne le format d'export (JSON/CSV)\n3. L'utilisateur choisit les données à exporter\n4. Le système génère le fichier\n5. Le système propose le partage ou l'enregistrement")
    ]

    for uc_title, uc_desc in use_cases:
        p = doc.add_paragraph()
        p.add_run(uc_title).bold = True

        for line in uc_desc.split('\n'):
            p = doc.add_paragraph()
            p.add_run(line).font.size = Pt(10)

        doc.add_paragraph()

    # 3.3 Diagramme de classes
    doc.add_heading("3.3 Diagramme de classes", level=2)

    p = doc.add_paragraph()
    p.add_run("Le diagramme de classes représente la structure statique du système, montrant les classes, leurs attributs, méthodes et relations.")

    doc.add_heading("3.3.1 Classes du domaine (Models)", level=3)

    doc.add_paragraph()
    p = doc.add_paragraph()
    p.add_run("[INSÉRER ICI : Diagramme de classes - Modèles de données - Figure 3.3]").italic = True
    p.add_run().add_break()
    p.add_run("Voir fichier : diagrammes/classes_models.mmd").font.color.rgb = RGBColor(0x64, 0x74, 0x8B)

    doc.add_paragraph()
    p = doc.add_paragraph()
    p.add_run("Description des classes principales :").bold = True

    classes_desc = [
        ("GestureLabel", "Représente un geste annoté complet. Contient un label textuel, un horodatage, et une collection d'échantillons (GestureSample). C'est l'entité principale persistée en base de données."),
        ("GestureSample", "Représente une occurrence unique d'un geste. Contient la durée de l'enregistrement et une série chronologique de points de données (DataPoint)."),
        ("DataPoint", "Point de données temporel contenant l'état des deux mains à un instant donné. Associe un timestamp à deux objets HandData."),
        ("HandData", "Données complètes d'une main : gyroscope, accéléromètre, angles d'Euler et 5 capteurs de flexion."),
        ("GyroData / AccelData / EulerData", "Structures de données 3D pour les différents types de capteurs inertiels."),
        ("ESPState", "État complet d'un module ESP32, utilisé pour le décodage du protocole binaire différentiel."),
        ("DecodedPacket", "Paquet binaire décodé contenant l'état des deux ESP32 et les métadonnées du paquet.")
    ]

    for class_name, class_desc in classes_desc:
        p = doc.add_paragraph()
        p.add_run(f"• {class_name} : ").bold = True
        p.add_run(class_desc)

    doc.add_heading("3.3.2 Classes de gestion d'état (Providers)", level=3)

    doc.add_paragraph()
    p = doc.add_paragraph()
    p.add_run("[INSÉRER ICI : Diagramme de classes - Providers - Figure 3.4]").italic = True
    p.add_run().add_break()
    p.add_run("Voir fichier : diagrammes/classes_providers.mmd").font.color.rgb = RGBColor(0x64, 0x74, 0x8B)

    doc.add_heading("3.3.3 Classes de services", level=3)

    doc.add_paragraph()
    p = doc.add_paragraph()
    p.add_run("[INSÉRER ICI : Diagramme de classes - Services - Figure 3.5]").italic = True
    p.add_run().add_break()
    p.add_run("Voir fichier : diagrammes/classes_services.mmd").font.color.rgb = RGBColor(0x64, 0x74, 0x8B)

    # 3.4 Diagramme de paquetages
    doc.add_heading("3.4 Diagramme de paquetages", level=2)

    p = doc.add_paragraph()
    p.add_run("Le diagramme de paquetages illustre l'organisation modulaire du code source et les dépendances entre les différents modules.")

    doc.add_paragraph()
    p = doc.add_paragraph()
    p.add_run("[INSÉRER ICI : Diagramme de paquetages - Figure 3.6]").italic = True
    p.add_run().add_break()
    p.add_run("Voir fichier : diagrammes/paquetages.mmd").font.color.rgb = RGBColor(0x64, 0x74, 0x8B)

    doc.add_paragraph()

    packages = [
        ("lib/models", "Contient les structures de données : sensor_data.dart, gesture_sample.dart, differential_decoder.dart"),
        ("lib/providers", "Gestion d'état réactive : connection_provider.dart, collection_provider.dart, database_provider.dart, theme_provider.dart"),
        ("lib/services", "Logique métier : websocket_service.dart, database_service.dart, export_service.dart"),
        ("lib/screens", "Écrans de l'application : home_screen.dart, connection_panel.dart, visualization_panel.dart, collection_panel.dart, dashboard_screen.dart, settings_panel.dart"),
        ("lib/widgets", "Composants réutilisables : record_button.dart, sensor_chart.dart, connection_status_indicator.dart, save_label_modal.dart"),
        ("lib/theme", "Configuration visuelle : app_theme.dart avec les couleurs, espacements et styles Material 3")
    ]

    for pkg_name, pkg_desc in packages:
        p = doc.add_paragraph()
        p.add_run(f"• {pkg_name} : ").bold = True
        p.add_run(pkg_desc)

    # 3.5 Diagrammes de séquence
    doc.add_heading("3.5 Diagrammes de séquence", level=2)

    p = doc.add_paragraph()
    p.add_run("Les diagrammes de séquence décrivent les interactions dynamiques entre les objets du système pour réaliser les cas d'utilisation.")

    doc.add_heading("3.5.1 Séquence système : Connexion WebSocket", level=3)

    doc.add_paragraph()
    p = doc.add_paragraph()
    p.add_run("[INSÉRER ICI : Diagramme de séquence système - Connexion - Figure 3.7]").italic = True
    p.add_run().add_break()
    p.add_run("Voir fichier : diagrammes/sequence_connexion_systeme.mmd").font.color.rgb = RGBColor(0x64, 0x74, 0x8B)

    doc.add_heading("3.5.2 Séquence technique : Établissement de connexion", level=3)

    doc.add_paragraph()
    p = doc.add_paragraph()
    p.add_run("[INSÉRER ICI : Diagramme de séquence technique - Connexion - Figure 3.8]").italic = True
    p.add_run().add_break()
    p.add_run("Voir fichier : diagrammes/sequence_connexion_technique.mmd").font.color.rgb = RGBColor(0x64, 0x74, 0x8B)

    doc.add_heading("3.5.3 Séquence système : Enregistrement d'un geste", level=3)

    doc.add_paragraph()
    p = doc.add_paragraph()
    p.add_run("[INSÉRER ICI : Diagramme de séquence système - Enregistrement - Figure 3.9]").italic = True
    p.add_run().add_break()
    p.add_run("Voir fichier : diagrammes/sequence_enregistrement_systeme.mmd").font.color.rgb = RGBColor(0x64, 0x74, 0x8B)

    doc.add_heading("3.5.4 Séquence technique : Capture et sauvegarde des données", level=3)

    doc.add_paragraph()
    p = doc.add_paragraph()
    p.add_run("[INSÉRER ICI : Diagramme de séquence technique - Capture - Figure 3.10]").italic = True
    p.add_run().add_break()
    p.add_run("Voir fichier : diagrammes/sequence_capture_technique.mmd").font.color.rgb = RGBColor(0x64, 0x74, 0x8B)

    doc.add_heading("3.5.5 Séquence technique : Export de données", level=3)

    doc.add_paragraph()
    p = doc.add_paragraph()
    p.add_run("[INSÉRER ICI : Diagramme de séquence technique - Export - Figure 3.11]").italic = True
    p.add_run().add_break()
    p.add_run("Voir fichier : diagrammes/sequence_export_technique.mmd").font.color.rgb = RGBColor(0x64, 0x74, 0x8B)

    # 3.6 Diagramme d'activité
    doc.add_heading("3.6 Diagramme d'activité", level=2)

    p = doc.add_paragraph()
    p.add_run("Le diagramme d'activité modélise le flux de travail principal de l'application : le processus complet de collecte et d'annotation des données gestuelles.")

    doc.add_paragraph()
    p = doc.add_paragraph()
    p.add_run("[INSÉRER ICI : Diagramme d'activité - Processus de collecte - Figure 3.12]").italic = True
    p.add_run().add_break()
    p.add_run("Voir fichier : diagrammes/activite_collecte.mmd").font.color.rgb = RGBColor(0x64, 0x74, 0x8B)

    doc.add_paragraph()
    p = doc.add_paragraph()
    p.add_run("Description du processus :")

    process_steps = [
        "L'utilisateur démarre l'application et accède au panneau de connexion",
        "Il configure les paramètres de connexion (IP, port) et initie la connexion",
        "Une fois connecté, il peut visualiser les données en temps réel",
        "Pour collecter des données, il définit le nombre d'échantillons souhaité",
        "Il démarre l'enregistrement et effectue le geste à capturer",
        "Il peut mettre en pause pour séparer les échantillons ou continuer",
        "Une fois satisfait, il arrête l'enregistrement",
        "Il attribue un label au geste et sauvegarde en base de données",
        "Il peut ensuite exporter les données ou continuer à collecter"
    ]

    for i, step in enumerate(process_steps, 1):
        p = doc.add_paragraph()
        p.add_run(f"{i}. {step}")

    # 3.7 Diagramme d'états
    doc.add_heading("3.7 Diagramme d'états", level=2)

    p = doc.add_paragraph()
    p.add_run("Le diagramme d'états représente les différents états du système d'enregistrement et les transitions possibles.")

    doc.add_paragraph()
    p = doc.add_paragraph()
    p.add_run("[INSÉRER ICI : Diagramme d'états - Session d'enregistrement - Figure 3.13]").italic = True
    p.add_run().add_break()
    p.add_run("Voir fichier : diagrammes/etats_enregistrement.mmd").font.color.rgb = RGBColor(0x64, 0x74, 0x8B)

    doc.add_paragraph()

    states_desc = [
        ("IDLE", "État initial. Aucun enregistrement en cours. L'utilisateur peut démarrer une nouvelle session."),
        ("RECORDING", "Capture active des données. Les DataPoints sont ajoutés à l'échantillon courant."),
        ("PAUSED", "Enregistrement en pause. L'échantillon courant est finalisé. L'utilisateur peut reprendre ou arrêter."),
        ("STOPPED", "Session terminée. Les échantillons sont prêts à être sauvegardés avec un label.")
    ]

    for state_name, state_desc in states_desc:
        p = doc.add_paragraph()
        p.add_run(f"• {state_name} : ").bold = True
        p.add_run(state_desc)

    # 3.8 Modèle de données
    doc.add_heading("3.8 Modèle de données", level=2)

    p = doc.add_paragraph()
    p.add_run("La base de données SQLite utilise un schéma simple mais efficace pour stocker les gestes annotés.")

    doc.add_heading("3.8.1 Schéma de la base de données", level=3)

    doc.add_paragraph()
    p = doc.add_paragraph()
    p.add_run("[INSÉRER ICI : Diagramme entité-relation - Figure 3.14]").italic = True
    p.add_run().add_break()
    p.add_run("Voir fichier : diagrammes/modele_donnees.mmd").font.color.rgb = RGBColor(0x64, 0x74, 0x8B)

    doc.add_heading("3.8.2 Table gesture_labels", level=3)

    table = doc.add_table(rows=8, cols=4)
    table.style = 'Table Grid'

    headers = ["Colonne", "Type", "Contrainte", "Description"]
    row = table.rows[0]
    for i, header in enumerate(headers):
        row.cells[i].text = header
        row.cells[i].paragraphs[0].runs[0].bold = True
        set_cell_shading(row.cells[i], "2563EB")
        row.cells[i].paragraphs[0].runs[0].font.color.rgb = RGBColor(255, 255, 255)

    columns = [
        ("id", "INTEGER", "PRIMARY KEY AUTOINCREMENT", "Identifiant unique"),
        ("label", "TEXT", "NOT NULL, INDEX", "Nom du geste (ex: 'A', 'Bonjour')"),
        ("timestamp", "TEXT", "NOT NULL, INDEX", "Date/heure de création (ISO 8601)"),
        ("sample_count", "INTEGER", "NOT NULL", "Nombre d'échantillons"),
        ("samples_json", "TEXT", "NOT NULL", "Données JSON des échantillons"),
        ("metadata_json", "TEXT", "NULLABLE", "Métadonnées optionnelles"),
        ("created_at", "TEXT", "DEFAULT CURRENT_TIMESTAMP", "Date de création en base")
    ]

    for i, (col, type_, constraint, desc) in enumerate(columns):
        row = table.rows[i + 1]
        row.cells[0].text = col
        row.cells[1].text = type_
        row.cells[2].text = constraint
        row.cells[3].text = desc

def add_implementation(doc):
    """Ajouter la section Implémentation"""
    doc.add_heading("4. Implémentation", level=1)

    # 4.1 Technologies
    doc.add_heading("4.1 Technologies utilisées", level=2)

    table = doc.add_table(rows=12, cols=3)
    table.style = 'Table Grid'

    headers = ["Technologie", "Version", "Rôle"]
    row = table.rows[0]
    for i, header in enumerate(headers):
        row.cells[i].text = header
        row.cells[i].paragraphs[0].runs[0].bold = True
        set_cell_shading(row.cells[i], "2563EB")
        row.cells[i].paragraphs[0].runs[0].font.color.rgb = RGBColor(255, 255, 255)

    technologies = [
        ("Flutter", "3.x", "Framework UI multi-plateforme"),
        ("Dart", "3.0+", "Langage de programmation"),
        ("Provider", "6.1.1", "Gestion d'état réactive"),
        ("SQLite (sqflite)", "2.3.0", "Base de données locale"),
        ("WebSocket Channel", "2.4.0", "Communication temps réel"),
        ("FL Chart", "0.65.0", "Visualisation de données"),
        ("Google Fonts", "6.1.0", "Typographie personnalisée (Inter)"),
        ("Flutter Animate", "4.3.0", "Animations fluides"),
        ("Share Plus", "7.2.1", "Partage de fichiers système"),
        ("File Picker", "10.3.7", "Sélection de fichiers"),
        ("UUID", "4.2.1", "Génération d'identifiants uniques")
    ]

    for i, (tech, version, role) in enumerate(technologies):
        row = table.rows[i + 1]
        row.cells[0].text = tech
        row.cells[1].text = version
        row.cells[2].text = role

    # 4.2 Structure du projet
    doc.add_heading("4.2 Structure du projet", level=2)

    p = doc.add_paragraph()
    p.add_run("L'arborescence du projet suit les conventions Flutter avec une organisation en couches :")

    structure = """
lib/
├── main.dart                 # Point d'entrée, configuration des providers
├── models/
│   ├── differential_decoder.dart   # Décodeur protocole binaire
│   ├── gesture_sample.dart         # Modèles GestureLabel, GestureSample
│   ├── sensor_data.dart            # Modèles capteurs (Gyro, Accel, etc.)
│   └── models.dart                 # Barrel export
├── providers/
│   ├── connection_provider.dart    # État connexion WebSocket
│   ├── collection_provider.dart    # État session d'enregistrement
│   ├── database_provider.dart      # État base de données
│   ├── theme_provider.dart         # État thème (clair/sombre)
│   └── providers.dart              # Barrel export
├── services/
│   ├── websocket_service.dart      # Communication WebSocket
│   ├── database_service.dart       # Opérations SQLite
│   ├── export_service.dart         # Export JSON/CSV
│   └── services.dart               # Barrel export
├── screens/
│   ├── home_screen.dart            # Navigation principale
│   ├── connection_panel.dart       # Configuration connexion
│   ├── visualization_panel.dart    # Graphiques temps réel
│   ├── collection_panel.dart       # Interface d'enregistrement
│   ├── dashboard_screen.dart       # Statistiques et gestion
│   ├── settings_panel.dart         # Paramètres
│   └── screens.dart                # Barrel export
├── widgets/
│   ├── record_button.dart          # Bouton d'enregistrement animé
│   ├── recorder_controls.dart      # Contrôles play/pause/stop
│   ├── sensor_chart.dart           # Graphiques capteurs
│   ├── connection_status_indicator.dart
│   ├── save_label_modal.dart       # Modal de sauvegarde
│   └── widgets.dart                # Barrel export
└── theme/
    └── app_theme.dart              # Thème Material 3
"""

    p = doc.add_paragraph()
    run = p.add_run(structure)
    run.font.name = 'Courier New'
    run.font.size = Pt(9)

    # 4.3 Composants principaux
    doc.add_heading("4.3 Composants principaux", level=2)

    doc.add_heading("4.3.1 WebSocketService", level=3)

    p = doc.add_paragraph()
    p.add_run("Le service WebSocket gère la communication bidirectionnelle avec les gants ESP32. Il supporte deux protocoles :")

    doc.add_paragraph("• Protocole JSON : Messages textuels structurés", style='List Bullet')
    doc.add_paragraph("• Protocole binaire : Encodage différentiel optimisé pour la bande passante", style='List Bullet')

    p = doc.add_paragraph()
    p.add_run("Caractéristiques techniques :")

    features = [
        "Reconnexion automatique avec backoff exponentiel (max 5 tentatives)",
        "Streams réactifs pour les données, statuts et erreurs",
        "Décodage binaire avec maintien d'état cumulatif",
        "Statistiques de performance (messages reçus, erreurs de décodage)"
    ]
    for feat in features:
        doc.add_paragraph(feat, style='List Bullet')

    doc.add_heading("4.3.2 DifferentialDecoder", level=3)

    p = doc.add_paragraph()
    p.add_run("Le décodeur différentiel interprète les paquets binaires optimisés envoyés par les ESP32. Le protocole utilise un masque de bits pour indiquer quels capteurs ont changé depuis le dernier paquet.")

    p = doc.add_paragraph()
    p.add_run("Structure d'un paquet binaire :").bold = True

    packet_structure = """
┌─────────────────┬────────────────┬──────────────────┬──────────────────┐
│ Timestamp (4B)  │ Bitmask (4B)   │ Deltas ESP1      │ Deltas ESP2      │
│ uint32 LE       │ uint32 LE      │ (variable)       │ (variable)       │
└─────────────────┴────────────────┴──────────────────┴──────────────────┘

Bitmask (28 bits utilisés) :
- Bits 0-4   : Capteurs de flexion ESP1 (5 capteurs)
- Bits 5-7   : Accéléromètre ESP1 (X, Y, Z)
- Bits 8-10  : Gyroscope ESP1 (X, Y, Z)
- Bits 11-13 : Angles d'Euler ESP1 (Yaw, Pitch, Roll)
- Bits 14-27 : Idem pour ESP2
"""

    p = doc.add_paragraph()
    run = p.add_run(packet_structure)
    run.font.name = 'Courier New'
    run.font.size = Pt(9)

    doc.add_heading("4.3.3 CollectionProvider", level=3)

    p = doc.add_paragraph()
    p.add_run("Le provider de collection orchestre le processus d'enregistrement des gestes. Il maintient une machine à états avec les transitions suivantes :")

    p = doc.add_paragraph()
    p.add_run("IDLE → RECORDING → PAUSED → STOPPED").bold = True

    p = doc.add_paragraph()
    p.add_run("Fonctionnalités principales :")

    coll_features = [
        "Souscription aux données WebSocket pendant l'enregistrement",
        "Création d'échantillons (GestureSample) à chaque pause/arrêt",
        "Compteur d'échantillons avec objectif configurable",
        "Possibilité d'annuler le dernier échantillon",
        "Génération de GestureLabel pour la persistance"
    ]
    for feat in coll_features:
        doc.add_paragraph(feat, style='List Bullet')

    doc.add_heading("4.3.4 DatabaseService", level=3)

    p = doc.add_paragraph()
    p.add_run("Le service de base de données encapsule toutes les opérations SQLite :")

    db_operations = [
        "CRUD complet sur les GestureLabel",
        "Recherche par label (exact ou partiel avec LIKE)",
        "Calcul de statistiques agrégées par label",
        "Suggestions d'auto-complétion pour les labels existants",
        "Export en CSV (résumé ou détaillé avec toutes les valeurs capteurs)"
    ]
    for op in db_operations:
        doc.add_paragraph(op, style='List Bullet')

    # 4.4 Protocole de communication
    doc.add_heading("4.4 Protocole de communication", level=2)

    p = doc.add_paragraph()
    p.add_run("La communication entre l'application et les gants ESP32 s'effectue via WebSocket sur le réseau local.")

    table = doc.add_table(rows=5, cols=2)
    table.style = 'Table Grid'

    headers = ["Paramètre", "Valeur"]
    row = table.rows[0]
    for i, header in enumerate(headers):
        row.cells[i].text = header
        row.cells[i].paragraphs[0].runs[0].bold = True
        set_cell_shading(row.cells[i], "2563EB")
        row.cells[i].paragraphs[0].runs[0].font.color.rgb = RGBColor(255, 255, 255)

    params = [
        ("Protocole", "WebSocket (ws://)"),
        ("Port par défaut", "81"),
        ("Format données", "Binaire (différentiel) ou JSON"),
        ("Débit typique", "100+ paquets/seconde")
    ]

    for i, (param, value) in enumerate(params):
        row = table.rows[i + 1]
        row.cells[0].text = param
        row.cells[1].text = value

def add_deployment(doc):
    """Ajouter la section Déploiement"""
    doc.add_heading("5. Déploiement", level=1)

    # 5.1 Architecture de déploiement
    doc.add_heading("5.1 Architecture de déploiement", level=2)

    p = doc.add_paragraph()
    p.add_run("[INSÉRER ICI : Diagramme de déploiement - Figure 5.1]").italic = True
    p.add_run().add_break()
    p.add_run("Voir fichier : diagrammes/deploiement.mmd").font.color.rgb = RGBColor(0x64, 0x74, 0x8B)

    doc.add_paragraph()
    p = doc.add_paragraph()
    p.add_run("L'architecture de déploiement comprend :")

    deployment_components = [
        ("Gants ESP32", "Deux modules ESP32 équipés de capteurs (gyroscope MPU6050, accéléromètre, capteurs de flexion). Ils hébergent un serveur WebSocket."),
        ("Réseau local", "Communication WiFi entre les gants et l'appareil exécutant Harmony Studio."),
        ("Application Harmony Studio", "Installée sur l'appareil de l'utilisateur (smartphone, tablette, ordinateur)."),
        ("Stockage local", "Base de données SQLite et fichiers d'export dans le répertoire Documents.")
    ]

    for comp_name, comp_desc in deployment_components:
        p = doc.add_paragraph()
        p.add_run(f"• {comp_name} : ").bold = True
        p.add_run(comp_desc)

    # 5.2 Prérequis
    doc.add_heading("5.2 Prérequis", level=2)

    doc.add_heading("5.2.1 Prérequis matériels", level=3)

    hardware_reqs = [
        "Deux gants équipés de modules ESP32 avec capteurs",
        "Réseau WiFi local",
        "Appareil compatible : smartphone Android/iOS, ordinateur Windows/macOS/Linux, ou navigateur web moderne"
    ]
    for req in hardware_reqs:
        doc.add_paragraph(req, style='List Bullet')

    doc.add_heading("5.2.2 Prérequis logiciels (développement)", level=3)

    software_reqs = [
        "Flutter SDK 3.x ou supérieur",
        "Dart SDK 3.0 ou supérieur",
        "Android Studio / Xcode (pour les builds mobiles)",
        "Visual Studio (pour les builds Windows)",
        "Git pour le contrôle de version"
    ]
    for req in software_reqs:
        doc.add_paragraph(req, style='List Bullet')

    # 5.3 Procédure d'installation
    doc.add_heading("5.3 Procédure d'installation", level=2)

    doc.add_heading("5.3.1 Installation depuis les sources", level=3)

    install_steps = """
# 1. Cloner le dépôt
git clone <repository_url>
cd harmony-studio

# 2. Installer les dépendances
flutter pub get

# 3. Vérifier la configuration Flutter
flutter doctor

# 4. Lancer l'application en mode debug
flutter run

# 5. Construire pour la production
flutter build apk          # Android
flutter build ios          # iOS
flutter build web          # Web
flutter build windows      # Windows
flutter build linux        # Linux
flutter build macos        # macOS
"""

    p = doc.add_paragraph()
    run = p.add_run(install_steps)
    run.font.name = 'Courier New'
    run.font.size = Pt(9)

    doc.add_heading("5.3.2 Configuration initiale", level=3)

    config_steps = [
        "Lancer l'application Harmony Studio",
        "Accéder au panneau de connexion",
        "Saisir l'adresse IP du serveur ESP32 (visible sur le moniteur série)",
        "Configurer le port (par défaut : 81)",
        "Cliquer sur \"Connecter\" pour établir la liaison"
    ]

    for i, step in enumerate(config_steps, 1):
        p = doc.add_paragraph()
        p.add_run(f"{i}. {step}")

def add_conclusion(doc):
    """Ajouter la section Conclusion"""
    doc.add_heading("6. Conclusion et Perspectives", level=1)

    doc.add_heading("6.1 Bilan du projet", level=2)

    p = doc.add_paragraph()
    p.add_run("Harmony Studio répond aux objectifs initiaux en proposant une solution complète de collecte et d'annotation de données gestuelles. L'application offre :")

    achievements = [
        "Une interface utilisateur moderne et intuitive, accessible sur multiples plateformes",
        "Une communication temps réel performante avec les gants ESP32 via WebSocket",
        "Un système de visualisation des données capteurs permettant le contrôle qualité",
        "Un workflow d'annotation efficace avec gestion des échantillons",
        "Une persistance locale robuste avec SQLite",
        "Des fonctionnalités d'export flexibles (JSON, CSV) pour l'exploitation des données"
    ]
    for ach in achievements:
        doc.add_paragraph(ach, style='List Bullet')

    doc.add_heading("6.2 Perspectives d'évolution", level=2)

    p = doc.add_paragraph()
    p.add_run("Plusieurs axes d'amélioration sont envisageables pour les versions futures :")

    perspectives = [
        ("Intégration ML", "Ajout d'un module de reconnaissance gestuelle embarqué utilisant TensorFlow Lite pour la classification en temps réel"),
        ("Synchronisation cloud", "Sauvegarde automatique des données vers un serveur distant pour la collaboration et la sauvegarde"),
        ("Enregistrement vidéo", "Capture vidéo synchronisée avec les données capteurs pour faciliter l'annotation"),
        ("Mode multi-utilisateur", "Gestion de profils utilisateurs pour les études avec plusieurs annotateurs"),
        ("Analyse avancée", "Outils de visualisation et de comparaison des gestes enregistrés"),
        ("API REST", "Exposition d'une API pour l'intégration avec d'autres outils de recherche")
    ]

    for persp_name, persp_desc in perspectives:
        p = doc.add_paragraph()
        p.add_run(f"• {persp_name} : ").bold = True
        p.add_run(persp_desc)

    doc.add_heading("6.3 Conclusion", level=2)

    p = doc.add_paragraph()
    p.add_run("Harmony Studio constitue une base solide pour la recherche en reconnaissance de la langue des signes. Son architecture modulaire et sa conception orientée utilisateur en font un outil adaptable aux besoins évolutifs des chercheurs. Le choix de Flutter garantit une portabilité maximale tout en offrant une expérience utilisateur de qualité sur toutes les plateformes.")

def add_annexes(doc):
    """Ajouter les annexes"""
    doc.add_heading("Annexes", level=1)

    doc.add_heading("Annexe A : Liste des diagrammes Mermaid", level=2)

    diagrams = [
        ("Figure 3.1", "architecture_couches.mmd", "Diagramme d'architecture en couches"),
        ("Figure 3.2", "cas_utilisation.mmd", "Diagramme de cas d'utilisation"),
        ("Figure 3.3", "classes_models.mmd", "Diagramme de classes - Modèles"),
        ("Figure 3.4", "classes_providers.mmd", "Diagramme de classes - Providers"),
        ("Figure 3.5", "classes_services.mmd", "Diagramme de classes - Services"),
        ("Figure 3.6", "paquetages.mmd", "Diagramme de paquetages"),
        ("Figure 3.7", "sequence_connexion_systeme.mmd", "Séquence système - Connexion"),
        ("Figure 3.8", "sequence_connexion_technique.mmd", "Séquence technique - Connexion"),
        ("Figure 3.9", "sequence_enregistrement_systeme.mmd", "Séquence système - Enregistrement"),
        ("Figure 3.10", "sequence_capture_technique.mmd", "Séquence technique - Capture"),
        ("Figure 3.11", "sequence_export_technique.mmd", "Séquence technique - Export"),
        ("Figure 3.12", "activite_collecte.mmd", "Diagramme d'activité - Collecte"),
        ("Figure 3.13", "etats_enregistrement.mmd", "Diagramme d'états - Enregistrement"),
        ("Figure 3.14", "modele_donnees.mmd", "Modèle entité-relation"),
        ("Figure 5.1", "deploiement.mmd", "Diagramme de déploiement")
    ]

    table = doc.add_table(rows=len(diagrams) + 1, cols=3)
    table.style = 'Table Grid'

    headers = ["Référence", "Fichier", "Description"]
    row = table.rows[0]
    for i, header in enumerate(headers):
        row.cells[i].text = header
        row.cells[i].paragraphs[0].runs[0].bold = True
        set_cell_shading(row.cells[i], "2563EB")
        row.cells[i].paragraphs[0].runs[0].font.color.rgb = RGBColor(255, 255, 255)

    for i, (ref, filename, desc) in enumerate(diagrams):
        row = table.rows[i + 1]
        row.cells[0].text = ref
        row.cells[1].text = filename
        row.cells[2].text = desc

    doc.add_heading("Annexe B : Glossaire", level=2)

    glossary = [
        ("ESP32", "Microcontrôleur Wi-Fi/Bluetooth utilisé dans les gants connectés"),
        ("WebSocket", "Protocole de communication bidirectionnelle full-duplex sur TCP"),
        ("Provider", "Pattern de gestion d'état réactive pour Flutter"),
        ("SQLite", "Système de gestion de base de données relationnelle légère"),
        ("Gyroscope", "Capteur mesurant la vitesse de rotation angulaire"),
        ("Accéléromètre", "Capteur mesurant l'accélération linéaire"),
        ("Capteur de flexion", "Capteur résistif mesurant la courbure des doigts"),
        ("Angles d'Euler", "Représentation de l'orientation 3D (Yaw, Pitch, Roll)"),
        ("Dataset", "Ensemble de données structurées pour l'entraînement ML"),
        ("Label", "Étiquette textuelle identifiant un geste"),
        ("Sample", "Échantillon : une occurrence enregistrée d'un geste"),
        ("DataPoint", "Point de données temporel avec l'état complet des capteurs")
    ]

    table = doc.add_table(rows=len(glossary) + 1, cols=2)
    table.style = 'Table Grid'

    headers = ["Terme", "Définition"]
    row = table.rows[0]
    for i, header in enumerate(headers):
        row.cells[i].text = header
        row.cells[i].paragraphs[0].runs[0].bold = True
        set_cell_shading(row.cells[i], "2563EB")
        row.cells[i].paragraphs[0].runs[0].font.color.rgb = RGBColor(255, 255, 255)

    for i, (term, definition) in enumerate(glossary):
        row = table.rows[i + 1]
        row.cells[0].text = term
        row.cells[1].text = definition

def main():
    """Fonction principale de génération du rapport"""
    doc = Document()

    # Configuration des styles
    style = doc.styles['Normal']
    style.font.name = 'Calibri'
    style.font.size = Pt(11)

    # Configuration des marges
    sections = doc.sections
    for section in sections:
        section.top_margin = Cm(2.5)
        section.bottom_margin = Cm(2.5)
        section.left_margin = Cm(2.5)
        section.right_margin = Cm(2.5)

    # Génération des sections
    create_title_page(doc)
    add_page_break(doc)

    add_toc_placeholder(doc)
    add_page_break(doc)

    add_introduction(doc)
    add_page_break(doc)

    add_analysis(doc)
    add_page_break(doc)

    add_conception(doc)
    add_page_break(doc)

    add_implementation(doc)
    add_page_break(doc)

    add_deployment(doc)
    add_page_break(doc)

    add_conclusion(doc)
    add_page_break(doc)

    add_annexes(doc)

    # Sauvegarde
    output_path = '/home/user/HS/Rapport_Conception_Harmony_Studio.docx'
    doc.save(output_path)
    print(f"Rapport généré avec succès : {output_path}")
    return output_path

if __name__ == "__main__":
    main()
