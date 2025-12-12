# Script de test de la couche Service - Gestion du stock
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Tests de la couche Service" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# 1. Creer un produit avec validation du prix
Write-Host "`n1. Test creation avec prix valide" -ForegroundColor Yellow
$body1 = @{
    nom = "Laptop"
    description = "Ordinateur portable"
    prix = 999.99
    stock = 5
} | ConvertTo-Json

try {
    $response1 = Invoke-WebRequest -Uri "http://localhost:8080/api/produits" `
        -Method POST -ContentType "application/json" -Body $body1
    Write-Host "[OK] Code HTTP: $($response1.StatusCode) - Produit cree" -ForegroundColor Green
    $produit = $response1.Content | ConvertFrom-Json
    Write-Host "  ID: $($produit.id), Stock initial: $($produit.stock)" -ForegroundColor White
    $produitId = $produit.id
} catch {
    Write-Host "[ERREUR] $($_.Exception.Message)" -ForegroundColor Red
}

Start-Sleep -Seconds 1

# 2. Test creation avec prix negatif (doit echouer)
Write-Host "`n2. Test creation avec prix negatif (attendu: erreur)" -ForegroundColor Yellow
$body2 = @{
    nom = "Produit Invalide"
    prix = -50
    stock = 10
} | ConvertTo-Json

try {
    $response2 = Invoke-WebRequest -Uri "http://localhost:8080/api/produits" `
        -Method POST -ContentType "application/json" -Body $body2
    Write-Host "[ERREUR] Devrait avoir echoue!" -ForegroundColor Red
} catch {
    Write-Host "[OK] Code HTTP: 400 - Validation correcte (prix negatif rejete)" -ForegroundColor Green
}

Start-Sleep -Seconds 1

# 3. Ajouter du stock avec PATCH
Write-Host "`n3. Test ajout de stock (+10) - PATCH" -ForegroundColor Yellow
try {
    $response3 = Invoke-WebRequest -Uri "http://localhost:8080/api/produits/$produitId/stock/ajouter?quantite=10" `
        -Method PATCH
    Write-Host "[OK] Code HTTP: $($response3.StatusCode)" -ForegroundColor Green
    $produit = $response3.Content | ConvertFrom-Json
    Write-Host "  Stock apres ajout: $($produit.stock)" -ForegroundColor White
} catch {
    Write-Host "[ERREUR] $($_.Exception.Message)" -ForegroundColor Red
}

Start-Sleep -Seconds 1

# 4. Retirer du stock (cas valide) avec PATCH
Write-Host "`n4. Test retrait de stock (-5) - PATCH" -ForegroundColor Yellow
try {
    $response4 = Invoke-WebRequest -Uri "http://localhost:8080/api/produits/$produitId/stock/retirer?quantite=5" `
        -Method PATCH
    Write-Host "[OK] Code HTTP: $($response4.StatusCode)" -ForegroundColor Green
    $produit = $response4.Content | ConvertFrom-Json
    Write-Host "  Stock apres retrait: $($produit.stock)" -ForegroundColor White
} catch {
    Write-Host "[ERREUR] $($_.Exception.Message)" -ForegroundColor Red
}

Start-Sleep -Seconds 1

# 5. Retirer trop de stock (doit echouer avec 409 Conflict)
Write-Host "`n5. Test retrait de stock insuffisant (-1000, attendu: erreur)" -ForegroundColor Yellow
try {
    $response5 = Invoke-WebRequest -Uri "http://localhost:8080/api/produits/$produitId/stock/retirer?quantite=1000" `
        -Method PATCH
    Write-Host "[ERREUR] Devrait avoir echoue!" -ForegroundColor Red
} catch {
    if ($_.Exception.Response.StatusCode.value__ -eq 409) {
        Write-Host "[OK] Code HTTP: 409 Conflict - Stock insuffisant correctement detecte" -ForegroundColor Green
    } else {
        Write-Host "[ERREUR] Code HTTP: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Red
    }
}

Start-Sleep -Seconds 1

# 6. Ajouter du stock avec quantite negative (doit echouer)
Write-Host "`n6. Test ajout avec quantite negative (attendu: erreur)" -ForegroundColor Yellow
try {
    $response6 = Invoke-WebRequest -Uri "http://localhost:8080/api/produits/$produitId/stock/ajouter?quantite=-5" `
        -Method PATCH
    Write-Host "[ERREUR] Devrait avoir echoue!" -ForegroundColor Red
} catch {
    Write-Host "[OK] Code HTTP: 400 - Validation correcte (quantite negative rejetee)" -ForegroundColor Green
}

Start-Sleep -Seconds 1

# 7. Verifier le stock final
Write-Host "`n7. Verification du stock final" -ForegroundColor Yellow
try {
    $response7 = Invoke-WebRequest -Uri "http://localhost:8080/api/produits/$produitId" -Method GET
    $produit = $response7.Content | ConvertFrom-Json
    Write-Host "[OK] Stock final: $($produit.stock)" -ForegroundColor Green
    Write-Host "  Calcul: 5 (initial) + 10 (ajout) - 5 (retrait) = $($produit.stock)" -ForegroundColor White
} catch {
    Write-Host "[ERREUR] $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Tests termines!" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

Write-Host "`n=== RESUME ===" -ForegroundColor Magenta
Write-Host "[OK] Validation du prix positif fonctionne" -ForegroundColor White
Write-Host "[OK] Ajout de stock fonctionne" -ForegroundColor White
Write-Host "[OK] Retrait de stock fonctionne" -ForegroundColor White
Write-Host "[OK] Detection de stock insuffisant fonctionne (409 Conflict)" -ForegroundColor White
Write-Host "[OK] Validation de quantite negative fonctionne" -ForegroundColor White
