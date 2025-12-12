# Tests des erreurs pour le rapport
# Listing 10 : Tests des erreurs

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Tests des erreurs - Rapport TP" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Test 1: Validation - Prix negatif
Write-Host "`n1. Test validation : prix negatif" -ForegroundColor Yellow
Write-Host "curl -X POST http://localhost:8080/api/produits \" -ForegroundColor Gray
Write-Host "  -H 'Content-Type: application/json' \" -ForegroundColor Gray
Write-Host "  -d '{`"nom`": `"Test`", `"prix`": -10, `"stock`": 5}'" -ForegroundColor Gray
Write-Host ""

try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/produits" `
        -Method POST -ContentType "application/json" `
        -Body '{"nom": "Test", "prix": -10, "stock": 5}'
    Write-Host "Erreur : devrait generer une erreur 400" -ForegroundColor Red
} catch {
    Write-Host "Reponse HTTP: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Green
    if ($_.ErrorDetails.Message) {
        Write-Host "Body: $($_.ErrorDetails.Message)" -ForegroundColor White
    }
}

Start-Sleep -Seconds 1

# Test 2: Validation - Nom vide
Write-Host "`n2. Test validation : nom vide" -ForegroundColor Yellow
Write-Host "curl -X POST http://localhost:8080/api/produits \" -ForegroundColor Gray
Write-Host "  -H 'Content-Type: application/json' \" -ForegroundColor Gray
Write-Host "  -d '{`"nom`": `"`", `"prix`": 100, `"stock`": 5}'" -ForegroundColor Gray
Write-Host ""

try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/produits" `
        -Method POST -ContentType "application/json" `
        -Body '{"nom": "", "prix": 100, "stock": 5}'
    Write-Host "Erreur : devrait generer une erreur 400" -ForegroundColor Red
} catch {
    Write-Host "Reponse HTTP: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Green
    if ($_.ErrorDetails.Message) {
        Write-Host "Body: $($_.ErrorDetails.Message)" -ForegroundColor White
    }
}

Start-Sleep -Seconds 1

# Test 3: Stock insuffisant
Write-Host "`n3. Test stock insuffisant" -ForegroundColor Yellow
Write-Host "curl -X PATCH http://localhost:8080/api/produits/1/stock/retirer?quantite=9999" -ForegroundColor Gray
Write-Host ""

# D'abord creer un produit pour avoir un ID valide
$produit = Invoke-RestMethod -Uri "http://localhost:8080/api/produits" `
    -Method POST -ContentType "application/json" `
    -Body '{"nom": "ProduitTest", "prix": 50, "stock": 10, "actif": true}' -ErrorAction SilentlyContinue

if ($produit) {
    Write-Host "Produit cree avec ID: $($produit.id), Stock: $($produit.stock)" -ForegroundColor Gray
    
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:8080/api/produits/$($produit.id)/stock/retirer?quantite=9999" `
            -Method PATCH
        Write-Host "Erreur : devrait generer une erreur 409" -ForegroundColor Red
    } catch {
        Write-Host "Reponse HTTP: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Green
        if ($_.ErrorDetails.Message) {
            Write-Host "Body: $($_.ErrorDetails.Message)" -ForegroundColor White
        }
    }
} else {
    Write-Host "Impossible de creer le produit de test" -ForegroundColor Red
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Tests termines" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
