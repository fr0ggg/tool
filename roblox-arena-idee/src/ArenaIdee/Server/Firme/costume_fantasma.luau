-- COSTUME DA FANTASMA (stella L, buff): ti infili il lenzuolo coi buchi e sparisci veloce, come sempre.
-- In piu' accanto a te spunta un bimbo travestito da fantasma col secchiello dei dolcetti: "BUUU... CHE
-- PAURA, EH?". Corre verso il nemico, ma il lenzuolo e' troppo lungo: "OPS!", ci inciampa e diventa un
-- fagotto bianco che ROTOLA dritto su di lui (cerchio d'avviso). "TA-DAA!": il bimbo sbuca fuori sorridente
-- e il secchiello si rovescia, facendo piovere caramelle tutto attorno: "DOLCETTI PER TUTTI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHEET = Color3.fromRGB(250, 250, 250)
	local GREY = Color3.fromRGB(205, 205, 210)
	local BUCKET = Color3.fromRGB(255, 140, 30)
	local CANDY = {
		Color3.fromRGB(255, 80, 120), Color3.fromRGB(90, 200, 255), Color3.fromRGB(255, 220, 60),
		Color3.fromRGB(120, 230, 110), Color3.fromRGB(200, 120, 255), Color3.fromRGB(255, 150, 60),
	}

	local function trick(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SHEET
		local c = G.fxColor(item.fx, BUCKET)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local sheet = S.part({ shape = "Ball", size = Vector3.new(2.4, 3, 2.4), color = cS, life = L })
		local hem = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 3, 3), color = item.colors[2] or GREY, life = L })
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.6, 0.3), color = Color3.fromRGB(20, 20, 25), life = L })
		end
		local bucket = S.part({ shape = "Cylinder", size = Vector3.new(1, 1.1, 1.1), color = BUCKET, life = L })
		local st = { pos = S.ground(G.pos(u) + side * 2.5), roll = 0, ball = 0 }
		S.loop(function(dt, t)
			if not sheet.Parent then
				return false
			end
			local f = CFrame.lookAt(st.pos, st.pos + d)
			if st.ball > 0 then
				local cf = f * CFrame.new(0, 1.4, 0) * CFrame.Angles(-st.roll, 0, 0)
				sheet.Size = Vector3.new(2.8, 2.8, 2.8)
				sheet.CFrame = cf
				hem.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
				eyes[1].CFrame = cf * CFrame.new(-0.45, 0.3, -1.3)
				eyes[2].CFrame = cf * CFrame.new(0.45, 0.3, -1.3)
				bucket.CFrame = cf * CFrame.new(1.3, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
			else
				local bob = math.abs(math.sin(t * 12)) * 0.3
				local cf = f * CFrame.new(0, 2.6 + bob, 0)
				sheet.Size = Vector3.new(2.4, 3, 2.4)
				sheet.CFrame = cf
				hem.CFrame = f * CFrame.new(0, 0.7 + bob, 0) * CFrame.Angles(0, 0, math.pi / 2)
				eyes[1].CFrame = cf * CFrame.new(-0.45, 0.4, -1.05)
				eyes[2].CFrame = cf * CFrame.new(0.45, 0.4, -1.05)
				bucket.CFrame = f * CFrame.new(1.5, 1.4 + bob, -0.3) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return true
		end, L)
		S.say(sheet, "BUUU... CHE PAURA, EH?", cS, 0.8)
		local start = st.pos
		local trip = S.ground(start:Lerp(P, 0.35))
		S.anim(0.6, function(a)
			st.pos = start:Lerp(trip, a)
		end)
		S.warn(P, 4, 1.3, c)
		S.seq({
			{ 0.6, function()
				S.say(sheet, "OPS!", cS, 0.5)
				S.show("glyphs", st.pos + UP * 4, { tx = "!", c = c, n = 3 })
				st.ball = 1
				local from = st.pos
				local to = S.ground(P + d * 1.5)
				S.anim(0.75, function(a)
					st.pos = from:Lerp(to, a)
					st.roll = a * math.pi * 6
				end)
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "ROTOLONE!", c = cS, size = 1.1 })
				local _, list = S.hit(u, P, 4, 5 * k, { knock = 22, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.2, 1, u)
				end
			end },
			{ 1.55, function()
				if not u.alive then
					return
				end
				st.ball = 0
				S.say(sheet, "TA-DAA!", c, 0.6)
				S.show("confetti", st.pos + UP * 3, { c = CANDY[1], c2 = CANDY[3], n = 10 })
				S.warn(P, 5.5, 0.85, c)
				for i = 1, 6 do
					local a = i * math.pi / 3
					local q = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * (2 + (i % 2) * 2))
					local cnd = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.6, 0.8), color = CANDY[i], neon = true, life = 1.5 })
					S.fly(cnd, bucket.Position, q + UP * 0.4, 0.8, 7, function()
						S.fade(cnd, 0.4)
					end, 2)
				end
			end },
			{ 2.4, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "DOLCETTI PER TUTTI!", c = CANDY[2], size = 1.2 })
				S.show("props", P + UP * 2, { c = CANDY[1], c2 = CANDY[4], n = 10, mode = "ball" })
				S.hit(u, P, 5.5, 6 * k, { knock = 12, up = 8, fx = item.fx, bag = bag })
			end },
			{ 2.9, function()
				S.fade(sheet, 0.4)
				S.fade(hem, 0.4)
				S.fade(eyes[1], 0.3)
				S.fade(eyes[2], 0.3)
				S.fade(bucket, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				trick(ps, item)
			end, "costume fantasma")
		end,
	}
end
