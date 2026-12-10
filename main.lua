
function love.load()
    WIDTH = 800
    HEIGHT = 600

    player = {
        x = 30,
        y = HEIGHT / 2 - 50,
        width = 15,
        height = 100,
        speed = 400
    }

    ai = {
        x = WIDTH - 45,
        y = HEIGHT / 2 - 50,
        width = 15,
        height = 100,
        speed = 250,
        targetY = HEIGHT / 2,
        reactionTimer = 0.8
    }

    ball = {
        x = WIDTH / 2,
        y = HEIGHT / 2,
        size = 15,
        speedX = 350,
        speedY = 150
    }

    playerScore = 0
    aiScore = 0
    winningScore = 5
    gameOver = false
    winner = ""

    scoreFont = love.graphics.newFont(40)
    winnerFont = love.graphics.newFont(50)
    messageFont = love.graphics.newFont(20)
end

function love.update(dt)
    if gameOver then
        return
    end

    if love.keyboard.isDown("w") then
        player.y = player.y - player.speed * dt
    end

    if love.keyboard.isDown("s") then
        player.y = player.y + player.speed * dt
    end

    player.y = math.max(0, math.min(HEIGHT - player.height, player.y))

    if ball.speedX > 0 then
        ai.reactionTimer = ai.reactionTimer - dt

        if ai.reactionTimer <= 0 then
            ai.targetY = ball.y + ball.size / 2 - ai.height / 2
            ai.reactionTimer = 0.25
        end
    else
        ai.targetY = HEIGHT / 2 - ai.height / 2
    end

    if ai.y < ai.targetY - 20 then
        ai.y = ai.y + ai.speed * dt
    elseif ai.y > ai.targetY + 20 then
        ai.y = ai.y - ai.speed * dt
    end

    ai.y = math.max(0, math.min(HEIGHT - ai.height, ai.y))

    ball.x = ball.x + ball.speedX * dt
    ball.y = ball.y + ball.speedY * dt

    if ball.y <= 0 then
        ball.y = 0
        ball.speedY = math.abs(ball.speedY)
    elseif ball.y + ball.size >= HEIGHT then
        ball.y = HEIGHT - ball.size
        ball.speedY = -math.abs(ball.speedY)
    end

    if ball.speedX < 0 and
     ball.x <= player.x + player.width and
     ball.x + ball.size >= player.x and
     ball.y + ball.size >= player.y and
     ball.y <= player.y + player.height then

      ball.x = player.x + player.width

      local hitPosition = (ball.y + ball.size / 2) - (player.y + player.height / 2)
      local normalizedHit = hitPosition / (player.height / 2)
      local angle = normalizedHit * math.rad(60)

      local speed = math.sqrt(ball.speedX^2 + ball.speedY^2) * 1.1

      ball.speedX = math.abs(speed * math.cos(angle))
      ball.speedY = speed * math.sin(angle)
    end

    if ball.speedX > 0 and
       ball.x + ball.size >= ai.x and
       ball.x <= ai.x + ai.width and
       ball.y + ball.size >= ai.y and
       ball.y <= ai.y + ai.height then

        ball.x = ai.x - ball.size

        local hitPosition = (ball.y + ball.size / 2) - (ai.y + ai.height / 2)
        local normalizedHit = hitPosition / (ai.height / 2)
        local angle = normalizedHit * math.rad(60)

        local speed = math.sqrt(ball.speedX^2 + ball.speedY^2) * 1.1

        ball.speedX = -math.abs(speed * math.cos(angle))
        ball.speedY = speed * math.sin(angle)

    end

    if ball.x > WIDTH then
        playerScore = playerScore + 1
        resetBall()
    elseif ball.x + ball.size < 0 then
        aiScore = aiScore + 1
        resetBall()
    end

    if playerScore >= winningScore then
        gameOver = true
        winner = "PLAYER WINS!"
    elseif aiScore >= winningScore then
        gameOver = true
        winner = "AI WINS!"
    end
end

function love.draw()
    love.graphics.setColor(1, 1, 1)

    love.graphics.line(WIDTH / 2, 0, WIDTH / 2, HEIGHT)

    love.graphics.rectangle("fill", player.x, player.y, player.width, player.height)
    love.graphics.rectangle("fill", ai.x, ai.y, ai.width, ai.height)
    love.graphics.rectangle("fill", ball.x, ball.y, ball.size, ball.size)

    love.graphics.setFont(scoreFont)

    love.graphics.printf(
        playerScore .. "       " .. aiScore,
        0, 30, WIDTH, "center"
    )

    if gameOver then
        love.graphics.setFont(winnerFont)

        love.graphics.printf(
            winner,
            0, HEIGHT / 2 - 60, WIDTH, "center"
        )

        love.graphics.setFont(messageFont)

        love.graphics.printf(
            "Press SPACE to restart",
            0, HEIGHT / 2 + 10, WIDTH, "center"
        )
    end
end

function resetBall()
    ball.x = WIDTH / 2
    ball.y = HEIGHT / 2

    ball.speedX = 450
    ball.speedY = math.random(-150, 150)

    if math.random(2) == 1 then
        ball.speedX = -ball.speedX
    end

    ai.targetY = HEIGHT / 2 - ai.height / 2
    ai.reactionTimer = 0.25
end

function love.keypressed(key)
    if key == "space" and gameOver then
        playerScore = 0
        aiScore = 0
        gameOver = false
        winner = ""

        player.y = HEIGHT / 2 - player.height / 2
        ai.y = HEIGHT / 2 - ai.height / 2

        resetBall()
    end
end
