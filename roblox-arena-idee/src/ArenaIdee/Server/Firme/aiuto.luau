-- AIUTO (stella T, summon): i due rinforzi arrivano e sparano come sempre. Ogni tanto uno prende la radio:
-- "QUI SQUADRA, SERVE AIUTO!"... "WOF! ARRIVO!": arriva di corsa un CANE PASTORE tutto contento. Prima porta
-- il legnetto al soldato ("LEGNETTO?" "DOPO!"), poi capisce: corre in tondo attorno al nemico come con le
-- pecore (il cerchio e' l'avviso), "WOF WOF!", e gli fa girare la testa. Alla fine gli salta addosso dalla
-- gioia, "SALTO DI GIOIA!", e si siede scodinzolando: "BRAVO CANE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUR = Color3.fromRGB(70, 55, 40)
	local WHITE = Color3.fromRGB(245, 240, 230)
	local STICK = Color3.fromRGB(150, 100, 50)
	local GREEN = Color3.fromRGB(90, 140, 60)

	local function help(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		if G.now() < (rec.aiutoBusy or 0) then
			return false
		end
		rec.aiutoBusy = G.now() + 8
		local item = rec.item
		local k = S.mul(item)
		local cG = item.colors[1] or GREEN
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 210, 60))
		local P = S.ground(G.pos(t))
		local home = me.pos
		S.hold(me, 3.4)
		local radio = S.part({ size = Vector3.new(0.6, 1, 0.4), color = Color3.fromRGB(50, 60, 40), life = 1.2, cf = CFrame.new(home + UP * 4.5) })
		local ant = S.part({ size = Vector3.new(0.1, 1.2, 0.1), color = Color3.fromRGB(30, 30, 30), life = 1.2, cf = CFrame.new(home + UP * 5.5) })
		S.say(me.model, "QUI SQUADRA, SERVE AIUTO!", cG, 0.8)
		S.show("glyphs", home + UP * 6, { tx = "...", c = cG, n = 3 })
		-- il cane arriva di lato col legnetto in bocca
		local side = Vector3.new(-G.flatDir(home, P).Z, 0, G.flatDir(home, P).X)
		local dog = S.prop("quad", "dog", { FUR, WHITE }, 3)
		S.remove(dog, 3.6)
		local stick = S.part({ size = Vector3.new(2, 0.25, 0.25), color = STICK, mat = "Wood", life = 1.1 })
		local st = { pos = S.ground(home + side * 18), face = -side, hop = 0, holdStick = true }
		S.loop(function(dt, tt)
			if not (dog.Parent and S.alive(rec)) then
				return false
			end
			local p = st.pos + UP * (math.abs(math.sin(tt * 14)) * st.hop)
			S.place(dog, CFrame.lookAt(p, p + st.face))
			if st.holdStick and stick.Parent then
				stick.CFrame = CFrame.lookAt(p + UP * 2 + st.face * 1.6, p + UP * 2 + st.face * 2.6) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return true
		end, 3.6)
		local function run(to, time, done)
			local from = st.pos
			st.face = G.flatDir(from, to)
			st.hop = 0.6
			S.anim(time, function(a)
				st.pos = from:Lerp(to, a)
			end, function()
				st.hop = 0
				if done then
					done()
				end
			end)
		end
		S.say(dog, "WOF! ARRIVO!", WHITE, 0.6)
		run(S.ground(home + side * 2.5), 0.45)
		local R = 5
		S.seq({
			{ 0.5, function()
				S.say(dog, "LEGNETTO?", WHITE, 0.5)
			end },
			{ 0.75, function()
				if me.alive then
					S.say(me.model, "DOPO!", cG, 0.5)
				end
				st.holdStick = false
				S.fly(stick, stick.Position, S.ground(home - side * 3) + UP * 0.2, 0.4, 3)
				S.warn(P, R, 1.15, c)
				run(S.ground(P - G.flatDir(home, P) * R), 0.25)
			end },
			{ 1.0, function()
				-- giri attorno al nemico come con le pecore
				local d0 = G.flatDir(home, P)
				local a0 = math.atan2(-d0.Z, -d0.X)
				st.hop = 0.6
				S.say(dog, "WOF WOF!", WHITE, 0.6)
				S.anim(0.85, function(a)
					local th = a0 + a * math.pi * 3
					st.pos = S.ground(P + Vector3.new(math.cos(th), 0, math.sin(th)) * R)
					st.face = Vector3.new(-math.sin(th), 0, math.cos(th))
				end)
			end },
			{ 1.9, function()
				st.hop = 0
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("glyphs", P + UP * 4, { tx = "@", c = c, n = 4, mode = "orbit" })
				local n, list = S.hit(me, P, R, 3 * k, { knock = 0, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.2)
				end
				S.warn(P, 3.5, 0.6, c)
				st.face = G.flatDir(st.pos, P)
			end },
			{ 2.1, function()
				local from = st.pos
				local to = S.ground(P + G.flatDir(P, from) * 1.2)
				S.say(dog, "SALTO DI GIOIA!", WHITE, 0.6)
				S.anim(0.4, function(a)
					st.pos = from:Lerp(to, a) + UP * (math.sin(a * math.pi) * 5)
				end)
			end },
			{ 2.5, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.fx("thud", { pos = P, r = 3.5 })
				S.show("props", P + UP * 2, { c = Color3.fromRGB(255, 120, 150), n = 6, mode = "ball", size = 0.4 })
				S.hit(me, P, 3.5, 7 * k, { knock = 10, up = 24, fx = item.fx, bag = rec })
			end },
			{ 2.8, function()
				if me.alive then
					S.say(me.model, "BRAVO CANE!", cG, 0.7)
				end
				S.pose(dog, "Tail", CFrame.Angles(0, 0.8, 0), 0.15)
				S.show("sparkle", st.pos + UP * 3, { c = WHITE, n = 6 })
			end },
			{ 3.2, function()
				if dog.Parent then
					S.fade(dog, 0.35)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 40,
				pause = 3,
				fn = function(me, t)
					return help(me, t, rec)
				end,
			}
		end,
	}
end
