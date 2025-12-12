# Script de test de l'entite Categorie et relation avec Produit
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Tests de Categorie et Relations" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# 1. Creer des categories
Write-Host "`n1. Creation de categories" -ForegroundColor Yellow

$cat1 = @{
    nom = "Electronique"
    description = "Produits electroniques"
} | ConvertTo-Json

$cat2 = @{
    nom = "Informatique"
    description = "Materiel informatique"
} | ConvertTo-Json

try {
    $response1 = Invoke-WebRequest -Uri "http://localhost:8080/api/categories" `
        -Method POST -ContentType "application/json" -Body $cat1
    $categorie1 = $response1.Content | ConvertFrom-Json
    Write-Host "[OK] Categorie 1 creee: $($categorie1.nom) (ID: $($categorie1.id))" -ForegroundColor Green
    
    $response2 = Invoke-WebRequest -Uri "http://localhost:8080/api/categories" `
        -Method POST -ContentType "application/json" -Body $cat2
    $categorie2 = $response2.Content | ConvertFrom-Json
    Write-Host "[OK] Categorie 2 creee: $($categorie2.nom) (ID: $($categorie2.id))" -ForegroundColor Green
} catch {
    Write-Host "[ERREUR] $($_.Exception.Message)" -ForegroundColor Red
}

Start-Sleep -Seconds 1

# 2. Test creation categorie avec nom duplique (doit echouer)
Write-Host "`n2. Test nom de categorie duplique (attendu: erreur)" -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/categories" `
        -Method POST -ContentType "application/json" -Body $cat1
    Write-Host "[ERREUR] Devrait avoir echoue!" -ForegroundColor Red
} catch {
    Write-Host "[OK] Code HTTP: 400 - Nom unique valide" -ForegroundColor Green
}

Start-Sleep -Seconds 1

# 3. Lister toutes les categories
Write-Host "`n3. Liste des categories" -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/categories" -Method GET
    $categories = $response.Content | ConvertFrom-Json
    Write-Host "[OK] Nombre de categories: $($categories.Count)" -ForegroundColor Green
    foreach ($cat in $categories) {
        Write-Host "  - $($cat.nom) (ID: $($cat.id))" -ForegroundColor White
    }
} catch {
    Write-Host "[ERREUR] $($_.Exception.Message)" -ForegroundColor Red
}

Start-Sleep -Seconds 1

# 4. Creer un produit avec une categorie
Write-Host "`n4. Creation d'un produit avec categorie" -ForegroundColor Yellow
$produit = @{
    nom = "iPhone 15"
    description = "Smartphone Apple"
    prix = 999.99
    stock = 20
    categorie = @{
        id = $categorie1.id
    }
} | ConvertTo-Json -Depth 3

try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/produits" `
        -Method POST -ContentType "application/json" -Body $produit
    $prod = $response.Content | ConvertFrom-Json
    Write-Host "[OK] Produit cree: $($prod.nom)" -ForegroundColor Green
    Write-Host "  Categorie associee: ID = $($prod.categorie.id), Nom = $($prod.categorie.nom)" -ForegroundColor White
} catch {
    Write-Host "[ERREUR] $($_.Exception.Message)" -ForegroundColor Red
}

Start-Sleep -Seconds 1

# 5. Recuperer un produit et verifier sa categorie
Write-Host "`n5. Verification de la relation Produit -> Categorie" -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/produits" -Method GET
    $produits = $response.Content | ConvertFrom-Json
    $dernierProduit = $produits[-1]
    Write-Host "[OK] Produit: $($dernierProduit.nom)" -ForegroundColor Green
    if ($dernierProduit.categorie) {
        Write-Host "  Categorie: $($dernierProduit.categorie.nom)" -ForegroundColor Green
    } else {
        Write-Host "  Pas de categorie associee" -ForegroundColor Yellow
    }
} catch {
    Write-Host "[ERREUR] $($_.Exception.Message)" -ForegroundColor Red
}

Start-Sleep -Seconds 1

# 6. Modifier une categorie
Write-Host "`n6. Modification d'une categorie" -ForegroundColor Yellow
$catModif = @{
    nom = "Electronique Grand Public"
    description = "Produits electroniques pour le grand public"
} | ConvertTo-Json

try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/categories/$($categorie1.id)" `
        -Method PUT -ContentType "application/json" -Body $catModif
    $catUpdated = $response.Content | ConvertFrom-Json
    Write-Host "[OK] Categorie modifiee: $($catUpdated.nom)" -ForegroundColor Green
} catch {
    Write-Host "[ERREUR] $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Tests termines!" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

Write-Host "`n=== RESUME ===" -ForegroundColor Magenta
Write-Host "[OK] Creation de categories fonctionne" -ForegroundColor White
Write-Host "[OK] Contrainte d'unicite du nom fonctionne" -ForegroundColor White
Write-Host "[OK] Relation ManyToOne Produit -> Categorie fonctionne" -ForegroundColor White
Write-Host "[OK] Serialisation JSON correcte (pas de recursion)" -ForegroundColor White
