-- GENIO (stella B): una lampada dorata compare per terra, trema e sbuffa fumo viola che gira a turbine;
-- il genio ne esce gonfiandosi: "ESPRIMI UN DESIDERIO!". In battaglia incrocia le braccia e fa girare
-- la ruota dei desideri (i fumetti scorrono veloci), poi ne esaudisce uno, ogni volta diverso:
--  - SUPER-SCUDO: una bolla dorata ti protegge e, gonfiandosi, respinge con una folata chi ti sta attorno;
--  - PIOGGIA DI MONETE: un cerchio dorato, poi cadono monete pesanti su chi c'e' sotto;
--  - CAPRETTA: un anello viola, "PUF!" e il nemico diventa una capretta (piccolo, lento, confuso: "BEEE!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SMOKE = Color3.fromRGB(150, 80, 220)
	local GOLD = Color3.fromRGB(255, 205, 60)

	local function coins(me, t, rec, k, done)
		local at = S.ground(G.pos(t))
		local R = 5
		S.warn(at, R, 0.85, GOLD)
		S.say(me.model, "PIOGGIA D'ORO!", GOLD, 0.9)
		S.show("glyphs", at + UP * 12, { tx = "$", c = GOLD, n = 10, r = R, dur = 1, mode = "rain" })
		for i = 1, 8 do
			G.after(0.35 + i * 0.07, function()
				if not S.alive(rec) then
					return
				end
				local off = Vector3.new(math.random(-40, 40) / 10, 0, math.random(-40, 40) / 10)
				local land = S.ground(at + off)
				local coin = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.8, 1.8), color = GOLD, mat = "Metal", life = 1.6 })
				S.fly(coin, land + UP * 22, land + UP * 0.3, 0.5, 0, function()
					S.fx("coins", { pos = land })
					S.fade(coin, 0.5)
				end, 3)
			end, "monete")
		end
		S.seq({
			{ 0.85, function()
				if me.alive and S.alive(rec) then
					S.hit(me, at, R, 6 * k, { knock = 10, bag = rec })
					S.say(at + UP * 3, "DLIN DLON!", GOLD, 0.7)
				end
			end },
			{ 1.15, function()
				if me.alive and S.alive(rec) then
					S.hit(me, at, R, 5 * k, { knock = 15, stun = 0.5, bag = rec })
				end
			end },
			{ 1.6, done },
		})
	end

	local function goat(me, t, rec, k, done)
		local at = S.ground(G.pos(t))
		S.warn(at, 3, 0.7, SMOKE)
		S.say(me.model, "PUF-PUF...", SMOKE, 0.8)
		S.seq({
			{ 0.7, function()
				if not (me.alive and S.alive(rec)) then
					done()
					return
				end
				S.fx("poof", { pos = at + UP * 2, r = 4, c = SMOKE })
				S.show("smoke", at, { c = SMOKE, n = 8, r = 3, dur = 1 })
				local _, list = S.hit(me, at, 3, 6 * k, { knock = 0, bag = rec })
				local o = list[1] and list[1].u
				if not o then
					S.say(at + UP * 3, "PUF?", SMOKE, 0.6)
					done()
					return
				end
				S.status(o, "shrink", 3, 1, me)
				S.status(o, "slow", 3, 0.5, me)
				S.status(o, "confuse", 1.2, 1, me)
				local g = S.prop("quad", "goat", { Color3.fromRGB(245, 240, 230), Color3.fromRGB(200, 180, 150) }, 3)
				S.anim(3, function(a)
					if o.alive and g.Parent then
						local p = S.ground(G.pos(o))
						S.place(g, CFrame.lookAt(p, p + (o.facing or Vector3.new(0, 0, -1))) * CFrame.new(0, math.abs(math.sin(a * 30)) * 0.5, 0))
					end
				end, function()
					if g.Parent then
						S.fx("poof", { pos = S.cf(g).Position, r = 3, c = SMOKE })
						S.remove(g)
					end
				end)
				for n = 0, 2 do
					G.after(0.2 + n * 0.9, function()
						if o.alive then
							S.say(G.pos(o) + UP * 3, "BEEE!", Color3.new(1, 1, 1), 0.7)
						end
					end, "capretta")
				end
				done()
			end },
		})
	end

	local function superShield(me, t, rec, k, done)
		local u = S.owner(rec)
		if u and u.alive then
			G.buff(u, "armor", 0.5, 4)
			local bubble = S.part({ shape = "Ball", size = Vector3.new(7, 7, 7), color = GOLD, mat = "Glass", transp = 0.7, life = 4.2 })
			S.anim(4, function(a)
				if u.alive and bubble.Parent then
					bubble.CFrame = CFrame.new(G.pos(u) + UP * 1)
					bubble.Transparency = 0.7 + 0.1 * math.sin(a * 30)
				end
			end, function()
				S.fx("pop", { pos = bubble.Position, r = 3, c = GOLD })
				S.remove(bubble)
			end)
			S.say(u.model, "SUPER-SCUDO!", GOLD, 1)
		end
		-- la bolla si gonfia e respinge tutti attorno a te con una folata (avviso ad anello)
		local center = (u and u.alive) and S.ground(G.pos(u)) or S.ground(me.pos)
		local R = 15
		S.warn(center, R, 0.7, Color3.fromRGB(200, 240, 255))
		S.say(me.model, "FFFUUUU!", Color3.fromRGB(200, 240, 255), 0.8)
		S.seq({
			{ 0.7, function()
				if me.alive and S.alive(rec) then
					S.fx("pulse", { pos = center, r = R, c = Color3.fromRGB(220, 240, 255) })
					S.fx("force", { c = GOLD, mode = "push", pos = center, r = R, time = 0.4 })
					S.show("ring", center, { c = GOLD, r = R, dur = 0.5 })
					local _, list = S.hit(me, center, R, 5 * k, { knock = 0, bag = rec })
					for i = 1, #list do
						local o = list[i].u
						G.knock(o, G.flatDir(center, G.pos(o)) * 80 + Vector3.new(0, 25, 0))
					end
				end
			end },
			{ 1, done },
		})
	end

	local WISHES = { { "SCUDO?", superShield }, { "MONETE?", coins }, { "CAPRETTA?", goat } }

	local function attack(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive) then
			return false
		end
		local k = S.mul(rec.item)
		me.busy = true
		me.dash = nil
		S.hold(me, 3.6)
		local function done()
			me.busy = nil
			S.release(me)
			if model.Parent then
				S.pose(model, "ArmL", CFrame.new(), 0.3)
				S.pose(model, "ArmR", CFrame.new(), 0.3)
			end
		end
		-- braccia incrociate e ruota dei desideri
		S.pose(model, "ArmL", CFrame.Angles(math.rad(80), math.rad(40), 0), 0.25)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(80), math.rad(-40), 0), 0.25)
		me.wish = (me.wish or 0) % 3 + 1
		local pick = me.wish
		for i = 0, 3 do
			G.after(i * 0.16, function()
				if model.Parent then
					S.say(model, WISHES[(pick + i) % 3 + 1][1], GOLD, 0.16)
				end
			end, "ruota")
		end
		S.show("tint", model, { c = SMOKE, dur = 0.6 })
		S.seq({ { 0.7, function()
			if not (me.alive and S.alive(rec) and t.alive) then
				done()
				return
			end
			S.say(model, "ESAUDITO!", GOLD, 0.6)
			S.pose(model, "ArmR", CFrame.Angles(math.rad(130), 0, 0), 0.2)
			WISHES[pick][2](me, t, rec, k, done)
		end } })
		return true
	end

	return {
		onSpawn = function(rec)
			for _, me in ipairs(rec.units) do
				if me.alive and me.model then
					local h = math.clamp(me.height or 6, 3, 14)
					local g = S.ground(me.pos)
					local f = me.facing or Vector3.new(0, 0, -1)
					-- la lampada dorata
					local body = S.part({ shape = "Ball", size = Vector3.new(1.6, 1, 1.2), cf = CFrame.new(g + UP * 0.5), color = GOLD, mat = "Metal", life = 2 })
					local spout = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.3, 0.3), cf = CFrame.lookAt(g + UP * 0.8 + f * 0.9, g + UP * 1.2 + f * 2) * CFrame.Angles(0, math.pi / 2, 0), color = GOLD, mat = "Metal", life = 2 })
					S.anim(1, function(a)
						if body.Parent then
							body.CFrame = CFrame.new(g + UP * 0.5) * CFrame.Angles(0, 0, math.sin(a * 40) * 0.15)
						end
					end)
					S.hold(me, 1.4)
					local h0 = me.hover or 0
					me.hover = h0 - h
					S.fx("vortex", { pos = g, r = 3, c = SMOKE, time = 1.2 })
					S.show("smoke", g, { c = SMOKE, n = 12, r = 2.5, dur = 1.3 })
					S.anim(1.2, function(a)
						if me.alive then
							me.hover = h0 - h * (1 - S.ease.back(a))
						end
					end, function()
						if me.alive and me.model then
							S.say(me.model, "ESPRIMI UN DESIDERIO!", GOLD, 1.4)
						end
						S.fx("poof", { pos = g, r = 2, c = SMOKE })
						S.remove(body)
						S.remove(spout)
					end)
				end
			end
		end,
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 30,
				pause = 3.2,
				next = G.now() + 1.8,
				fn = function(me, t)
					return attack(me, t, rec)
				end,
			}
		end,
	}
end
