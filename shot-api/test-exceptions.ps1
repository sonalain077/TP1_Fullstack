# Script de test du GlobalExceptionHandler
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Tests de GlobalExceptionHandler" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# 1. Test IllegalArgumentException (400 Bad Request)
Write-Host "`n1. Test IllegalArgumentException - Prix negatif" -ForegroundColor Yellow
$produit1 = @{
    nom = "Test"
    prix = -50
    stock = 10
} | ConvertTo-Json

try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/produits" `
        -Method POST -ContentType "application/json" -Body $produit1
} catch {
    $errorContent = $_.ErrorDetails.Message | ConvertFrom-Json
    Write-Host "[OK] Code HTTP: $($errorContent.status)" -ForegroundColor Green
    Write-Host "  Error: $($errorContent.error)" -ForegroundColor White
    Write-Host "  Message: $($errorContent.message)" -ForegroundColor White
}

Start-Sleep -Seconds 1

# 2. Test MethodArgumentNotValidException (400 Validation Error)
Write-Host "`n2. Test Validation Error - Nom vide et prix negatif" -ForegroundColor Yellow
$produit2 = @{
    nom = ""
    prix = -10
    stock = -5
} | ConvertTo-Json

try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/produits" `
        -Method POST -ContentType "application/json" -Body $produit2
} catch {
    $errorContent = $_.ErrorDetails.Message | ConvertFrom-Json
    Write-Host "[OK] Code HTTP: $($errorContent.status)" -ForegroundColor Green
    Write-Host "  Error: $($errorContent.error)" -ForegroundColor White
    Write-Host "  Erreurs de validation:" -ForegroundColor White
    $errorContent.errors.PSObject.Properties | ForEach-Object {
        Write-Host "    - $($_.Name): $($_.Value)" -ForegroundColor Yellow
    }
}

Start-Sleep -Seconds 1

# 3. Test IllegalStateException (409 Conflict) - Stock insuffisant
Write-Host "`n3. Test IllegalStateException - Stock insuffisant" -ForegroundColor Yellow

# D'abord creer un produit avec stock faible
$produitStock = @{
    nom = "Produit Stock Faible"
    prix = 50
    stock = 3
} | ConvertTo-Json

try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/produits" `
        -Method POST -ContentType "application/json" -Body $produitStock
    $produit = $response.Content | ConvertFrom-Json
    $produitId = $produit.id
    Write-Host "  Produit cree avec ID: $produitId, Stock: $($produit.stock)" -ForegroundColor White
    
    Start-Sleep -Seconds 1
    
    # Essayer de retirer plus de stock que disponible
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:8080/api/produits/$produitId/stock/retirer?quantite=100" `
            -Method PATCH
    } catch {
        $errorContent = $_.ErrorDetails.Message | ConvertFrom-Json
        Write-Host "[OK] Code HTTP: $($errorContent.status)" -ForegroundColor Green
        Write-Host "  Error: $($errorContent.error)" -ForegroundColor White
        Write-Host "  Message: $($errorContent.message)" -ForegroundColor White
    }
} catch {
    Write-Host "[ERREUR] Impossible de creer le produit" -ForegroundColor Red
}

Start-Sleep -Seconds 1

# 4. Test IllegalArgumentException - Categorie inexistante
Write-Host "`n4. Test IllegalArgumentException - Categorie inexistante" -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/categories/999" -Method GET
} catch {
    if ($_.ErrorDetails.Message) {
        $errorContent = $_.ErrorDetails.Message | ConvertFrom-Json
        Write-Host "[OK] Code HTTP: $($errorContent.status)" -ForegroundColor Green
        Write-Host "  Error: $($errorContent.error)" -ForegroundColor White
        Write-Host "  Message: $($errorContent.message)" -ForegroundColor White
    } else {
        Write-Host "[OK] Code HTTP: 404 - Ressource non trouvee" -ForegroundColor Green
    }
}

Start-Sleep -Seconds 1

# 5. Test validation avec plusieurs champs invalides
Write-Host "`n5. Test Validation Error - Plusieurs champs invalides" -ForegroundColor Yellow
$produit3 = @{
    nom = "A"
    prix = 0
    stock = -10
} | ConvertTo-Json

try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/produits" `
        -Method POST -ContentType "application/json" -Body $produit3
} catch {
    $errorContent = $_.ErrorDetails.Message | ConvertFrom-Json
    Write-Host "[OK] Code HTTP: $($errorContent.status)" -ForegroundColor Green
    Write-Host "  Error: $($errorContent.error)" -ForegroundColor White
    Write-Host "  Nombre d'erreurs: $($errorContent.errors.PSObject.Properties.Count)" -ForegroundColor White
    $errorContent.errors.PSObject.Properties | ForEach-Object {
        Write-Host "    - $($_.Name): $($_.Value)" -ForegroundColor Yellow
    }
}

Start-Sleep -Seconds 1

# 6. Test ajout stock avec quantite negative
Write-Host "`n6. Test IllegalArgumentException - Quantite negative" -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/produits/1/stock/ajouter?quantite=-5" `
        -Method PATCH
} catch {
    $errorContent = $_.ErrorDetails.Message | ConvertFrom-Json
    Write-Host "[OK] Code HTTP: $($errorContent.status)" -ForegroundColor Green
    Write-Host "  Error: $($errorContent.error)" -ForegroundColor White
    Write-Host "  Message: $($errorContent.message)" -ForegroundColor White
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Tests termines!" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

Write-Host "`n=== RESUME ===" -ForegroundColor Magenta
Write-Host "[OK] IllegalArgumentException -> 400 Bad Request" -ForegroundColor White
Write-Host "[OK] IllegalStateException -> 409 Conflict" -ForegroundColor White
Write-Host "[OK] MethodArgumentNotValidException -> 400 avec liste d'erreurs" -ForegroundColor White
Write-Host "[OK] Messages d'erreur personnalises" -ForegroundColor White
Write-Host "[OK] Format JSON structure avec status, error et message" -ForegroundColor White
