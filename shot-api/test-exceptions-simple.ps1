# Script de test simplifie du GlobalExceptionHandler
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Tests de GlobalExceptionHandler" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

$baseUrl = "http://localhost:8080/api"

# Test 1: IllegalArgumentException - Prix negatif (400)
Write-Host "`n1. Test IllegalArgumentException - Prix negatif" -ForegroundColor Yellow
try {
    Invoke-RestMethod -Uri "$baseUrl/produits" -Method Post -ContentType "application/json" `
        -Body '{"nom":"Test","prix":-10,"stock":5,"actif":true}'
    Write-Host "[ERREUR] Devrait generer une erreur" -ForegroundColor Red
} catch {
    $code = $_.Exception.Response.StatusCode.value__
    if ($code -eq 400) {
        Write-Host "[OK] Code HTTP: 400 - IllegalArgumentException" -ForegroundColor Green
    } else {
        Write-Host "[ERREUR] Code HTTP: $code (attendu 400)" -ForegroundColor Red
    }
}

Start-Sleep -Milliseconds 500

# Test 2: MethodArgumentNotValidException - Validation (400)
Write-Host "`n2. Test Validation - Nom vide" -ForegroundColor Yellow
try {
    Invoke-RestMethod -Uri "$baseUrl/produits" -Method Post -ContentType "application/json" `
        -Body '{"nom":"","prix":50,"stock":5,"actif":true}'
    Write-Host "[ERREUR] Devrait generer une erreur" -ForegroundColor Red
} catch {
    $code = $_.Exception.Response.StatusCode.value__
    if ($code -eq 400) {
        Write-Host "[OK] Code HTTP: 400 - MethodArgumentNotValidException" -ForegroundColor Green
    } else {
        Write-Host "[ERREUR] Code HTTP: $code (attendu 400)" -ForegroundColor Red
    }
}

Start-Sleep -Milliseconds 500

# Test 3: IllegalStateException - Stock insuffisant (409)
Write-Host "`n3. Test IllegalStateException - Stock insuffisant" -ForegroundColor Yellow
try {
    # Creer un produit avec stock = 2
    $prod = Invoke-RestMethod -Uri "$baseUrl/produits" -Method Post -ContentType "application/json" `
        -Body '{"nom":"ProduitStockTest","prix":50,"stock":2,"actif":true}'
    Write-Host "  Produit cree (ID: $($prod.id), Stock: 2)" -ForegroundColor Gray
    
    # Essayer de retirer 10 unites
    Invoke-RestMethod -Uri "$baseUrl/produits/$($prod.id)/stock/retirer?quantite=10" -Method Patch
    Write-Host "[ERREUR] Devrait generer une erreur" -ForegroundColor Red
} catch {
    $code = $_.Exception.Response.StatusCode.value__
    if ($code -eq 409) {
        Write-Host "[OK] Code HTTP: 409 - IllegalStateException" -ForegroundColor Green
    } else {
        Write-Host "[ERREUR] Code HTTP: $code (attendu 409)" -ForegroundColor Red
    }
}

Start-Sleep -Milliseconds 500

# Test 4: Validation multiple champs
Write-Host "`n4. Test Validation - Plusieurs champs invalides" -ForegroundColor Yellow
try {
    Invoke-RestMethod -Uri "$baseUrl/produits" -Method Post -ContentType "application/json" `
        -Body '{"nom":"","prix":-5,"stock":-3,"actif":true}'
    Write-Host "[ERREUR] Devrait generer une erreur" -ForegroundColor Red
} catch {
    $code = $_.Exception.Response.StatusCode.value__
    if ($code -eq 400) {
        Write-Host "[OK] Code HTTP: 400 - MethodArgumentNotValidException (multiple)" -ForegroundColor Green
    } else {
        Write-Host "[ERREUR] Code HTTP: $code (attendu 400)" -ForegroundColor Red
    }
}

Start-Sleep -Milliseconds 500

# Test 5: Ressource non trouvee (404) - pas gere par GlobalExceptionHandler
Write-Host "`n5. Test 404 - Ressource non trouvee" -ForegroundColor Yellow
try {
    Invoke-RestMethod -Uri "$baseUrl/produits/999999" -Method Get
    Write-Host "[ERREUR] Devrait generer une erreur" -ForegroundColor Red
} catch {
    $code = $_.Exception.Response.StatusCode.value__
    if ($code -eq 404) {
        Write-Host "[OK] Code HTTP: 404 - Not Found" -ForegroundColor Green
    } else {
        Write-Host "[ERREUR] Code HTTP: $code (attendu 404)" -ForegroundColor Red
    }
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Tests termines!" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
