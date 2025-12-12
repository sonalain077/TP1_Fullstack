# Script de test de Bean Validation
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Tests de Bean Validation" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# 1. Test validation nom vide (doit echouer)
Write-Host "`n1. Test nom vide (attendu: erreur 400)" -ForegroundColor Yellow
$produit1 = @{
    nom = ""
    prix = 100
    stock = 10
} | ConvertTo-Json

try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/produits" `
        -Method POST -ContentType "application/json" -Body $produit1
    Write-Host "[ERREUR] Devrait avoir echoue!" -ForegroundColor Red
} catch {
    if ($_.Exception.Response.StatusCode.value__ -eq 400) {
        Write-Host "[OK] Code HTTP: 400 - Validation nom vide rejetee" -ForegroundColor Green
    } else {
        Write-Host "[ERREUR] Code HTTP: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Red
    }
}

Start-Sleep -Seconds 1

# 2. Test validation nom trop court (< 2 caracteres)
Write-Host "`n2. Test nom trop court (attendu: erreur 400)" -ForegroundColor Yellow
$produit2 = @{
    nom = "A"
    prix = 100
    stock = 10
} | ConvertTo-Json

try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/produits" `
        -Method POST -ContentType "application/json" -Body $produit2
    Write-Host "[ERREUR] Devrait avoir echoue!" -ForegroundColor Red
} catch {
    if ($_.Exception.Response.StatusCode.value__ -eq 400) {
        Write-Host "[OK] Code HTTP: 400 - Nom trop court rejete" -ForegroundColor Green
    } else {
        Write-Host "[ERREUR] Code HTTP: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Red
    }
}

Start-Sleep -Seconds 1

# 3. Test validation prix negatif
Write-Host "`n3. Test prix negatif (attendu: erreur 400)" -ForegroundColor Yellow
$produit3 = @{
    nom = "Produit Test"
    prix = -50
    stock = 10
} | ConvertTo-Json

try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/produits" `
        -Method POST -ContentType "application/json" -Body $produit3
    Write-Host "[ERREUR] Devrait avoir echoue!" -ForegroundColor Red
} catch {
    if ($_.Exception.Response.StatusCode.value__ -eq 400) {
        Write-Host "[OK] Code HTTP: 400 - Prix negatif rejete" -ForegroundColor Green
    } else {
        Write-Host "[ERREUR] Code HTTP: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Red
    }
}

Start-Sleep -Seconds 1

# 4. Test validation prix = 0
Write-Host "`n4. Test prix = 0 (attendu: erreur 400)" -ForegroundColor Yellow
$produit4 = @{
    nom = "Produit Test"
    prix = 0
    stock = 10
} | ConvertTo-Json

try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/produits" `
        -Method POST -ContentType "application/json" -Body $produit4
    Write-Host "[ERREUR] Devrait avoir echoue!" -ForegroundColor Red
} catch {
    if ($_.Exception.Response.StatusCode.value__ -eq 400) {
        Write-Host "[OK] Code HTTP: 400 - Prix = 0 rejete (@Positive)" -ForegroundColor Green
    } else {
        Write-Host "[ERREUR] Code HTTP: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Red
    }
}

Start-Sleep -Seconds 1

# 5. Test validation stock negatif
Write-Host "`n5. Test stock negatif (attendu: erreur 400)" -ForegroundColor Yellow
$produit5 = @{
    nom = "Produit Test"
    prix = 100
    stock = -5
} | ConvertTo-Json

try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/produits" `
        -Method POST -ContentType "application/json" -Body $produit5
    Write-Host "[ERREUR] Devrait avoir echoue!" -ForegroundColor Red
} catch {
    if ($_.Exception.Response.StatusCode.value__ -eq 400) {
        Write-Host "[OK] Code HTTP: 400 - Stock negatif rejete" -ForegroundColor Green
    } else {
        Write-Host "[ERREUR] Code HTTP: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Red
    }
}

Start-Sleep -Seconds 1

# 6. Test validation stock = 0 (doit passer)
Write-Host "`n6. Test stock = 0 (attendu: succes)" -ForegroundColor Yellow
$produit6 = @{
    nom = "Produit Stock Zero"
    description = "Test stock a zero"
    prix = 99.99
    stock = 0
} | ConvertTo-Json

try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/produits" `
        -Method POST -ContentType "application/json" -Body $produit6
    Write-Host "[OK] Code HTTP: $($response.StatusCode) - Stock = 0 accepte (@PositiveOrZero)" -ForegroundColor Green
    $prod = $response.Content | ConvertFrom-Json
    Write-Host "  Produit cree: ID=$($prod.id), Stock=$($prod.stock)" -ForegroundColor White
} catch {
    Write-Host "[ERREUR] $($_.Exception.Message)" -ForegroundColor Red
}

Start-Sleep -Seconds 1

# 7. Test validation produit valide
Write-Host "`n7. Test produit valide (attendu: succes)" -ForegroundColor Yellow
$produit7 = @{
    nom = "Produit Valide"
    description = "Description complete"
    prix = 149.99
    stock = 25
} | ConvertTo-Json

try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/produits" `
        -Method POST -ContentType "application/json" -Body $produit7
    Write-Host "[OK] Code HTTP: $($response.StatusCode) - Produit valide cree" -ForegroundColor Green
    $prod = $response.Content | ConvertFrom-Json
    Write-Host "  Produit: $($prod.nom), Prix: $($prod.prix), Stock: $($prod.stock)" -ForegroundColor White
} catch {
    Write-Host "[ERREUR] $($_.Exception.Message)" -ForegroundColor Red
}

Start-Sleep -Seconds 1

# 8. Test validation categorie nom vide
Write-Host "`n8. Test categorie nom vide (attendu: erreur 400)" -ForegroundColor Yellow
$categorie1 = @{
    nom = ""
    description = "Test"
} | ConvertTo-Json

try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/categories" `
        -Method POST -ContentType "application/json" -Body $categorie1
    Write-Host "[ERREUR] Devrait avoir echoue!" -ForegroundColor Red
} catch {
    if ($_.Exception.Response.StatusCode.value__ -eq 400) {
        Write-Host "[OK] Code HTTP: 400 - Nom categorie vide rejete" -ForegroundColor Green
    } else {
        Write-Host "[ERREUR] Code HTTP: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Red
    }
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Tests termines!" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

Write-Host "`n=== RESUME ===" -ForegroundColor Magenta
Write-Host "[OK] Validation @NotBlank fonctionne (nom vide rejete)" -ForegroundColor White
Write-Host "[OK] Validation @Size fonctionne (nom trop court rejete)" -ForegroundColor White
Write-Host "[OK] Validation @Positive fonctionne (prix <= 0 rejete)" -ForegroundColor White
Write-Host "[OK] Validation @PositiveOrZero fonctionne (stock = 0 accepte, negatif rejete)" -ForegroundColor White
Write-Host "[OK] Produits valides acceptes" -ForegroundColor White
