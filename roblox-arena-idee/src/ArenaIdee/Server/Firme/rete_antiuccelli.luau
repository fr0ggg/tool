-- RETE ANTIUCCELLI (stella Q, trap): le reti che impigliano restano. In piu' sopra il nemico si tende una
-- rete verde fra quattro paletti, e un merlo sfacciato ci atterra sopra e la usa come TRAMPOLINO: "CIP!",
-- "BOING!", e a ogni rimbalzo la rete gli schiaccia la testa (il cerchio e' l'avviso). Poi il merlo becca il
-- nodo, "TIC!": la rete cade e avvolge il nemico come un fagotto di ciliegie, i paletti lo tirano su in aria
-- e lo lasciano ricadere, "PLUF!". Il merlo invece resta libero e se ne vola via: "TUTTO TUO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(70, 150, 70)
	local WOOD = Color3.fromRGB(150, 110, 70)
	local BLACK = Color3.fromRGB(35, 35, 40)
	local BEAK = Color3.fromRGB(255, 170, 40)

	-- un paletto dritto fra due punti
	local function bar(p, a, b)
		local len = (b - a).Magnitude
		if len < 0.05 then
			return
		end
		p.Size = Vector3.new(0.35, 0.35, len)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cN = item.colors[1] or GREEN
			local c = G.fxColor(item.fx, cN)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.9
				local W = 7
				local poles, strips = {}, {}
				for i = 1, 4 do
					poles[i] = S.part({ size = Vector3.new(0.35, 0.35, 1), color = WOOD, mat = "Wood", life = L })
				end
				local net = S.part({ size = Vector3.new(W, 0.12, W), color = cN, mat = "Fabric", transp = 0.55, life = L })
				for i = 1, 6 do
					strips[i] = S.part({ size = Vector3.new(0.12, 0.12, W), color = cN, life = L })
				end
				local bundle = S.part({ shape = "Ball", size = Vector3.new(4.6, 5.4, 4.6), color = cN, mat = "Fabric", transp = 1, life = L })
				local body = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.1, 1.6), color = BLACK, life = L })
				local head = S.part({ shape = "Ball", size = Vector3.new(0.85, 0.85, 0.85), color = BLACK, life = L })
				local beak = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.3, 0.6), color = BEAK, life = L })
				local tail = S.part({ size = Vector3.new(0.6, 0.12, 0.9), color = BLACK, life = L })
				local st = { pole = 0, h = 6.5, sag = 0, wrap = 0, lift = 0, hop = 0, bird = P + UP * 22 - d * 18, onNet = false, flap = 1 }
				S.loop(function(dt, t)
					if not net.Parent then
						return false
					end
					local ph = st.pole * st.h
					local half = W / 2 * (1 - 0.6 * st.wrap)
					local topY = ph * (1 - st.wrap) + (4.5 + st.lift) * st.wrap
					for i = 1, 4 do
						local sx = (i == 1 or i == 4) and 1 or -1
						local sz = (i <= 2) and 1 or -1
						local base = P + side * sx * W / 2 + d * sz * W / 2
						local top = P + side * sx * half + d * sz * half + UP * math.max(0.4, topY)
						bar(poles[i], base, top)
					end
					local C = P + UP * math.max(0.3, ph - st.sag)
					local hid = st.wrap > 0.05
					net.CFrame = CFrame.lookAt(C, C + d)
					net.Transparency = hid and 1 or 0.55
					for i = 1, 6 do
						local o = ((i - 1) % 3 - 1) * W / 3
						local cf = (i <= 3) and CFrame.lookAt(C + side * o, C + side * o + d) or CFrame.lookAt(C + d * o, C + d * o + side)
						strips[i].CFrame = cf * CFrame.new(0, 0.08, 0)
						strips[i].Transparency = hid and 1 or 0
					end
					if hid then
						bundle.Transparency = 0.3
						bundle.CFrame = CFrame.new(P + UP * (2.7 + st.lift)) * CFrame.Angles(0, t * 2, math.sin(t * 9) * 0.1)
					end
					local bp = st.onNet and (C + UP * (0.7 + st.hop)) or st.bird
					local cf = CFrame.lookAt(bp, bp + d)
					body.CFrame = cf
					head.CFrame = cf * CFrame.new(0, 0.45, -0.75)
					beak.CFrame = cf * CFrame.new(0, 0.4, -1.3) * CFrame.Angles(0, math.pi, 0)
					tail.CFrame = cf * CFrame.new(0, 0.25, 1) * CFrame.Angles(0.3 + math.sin(t * 22) * 0.3 * st.flap, 0, 0)
					return true
				end, L)
				S.anim(0.3, function(a)
					st.pole = S.ease.back(a)
				end)
				local from = st.bird
				S.anim(0.5, function(a)
					st.bird = from:Lerp(P + UP * (st.h + 0.7), S.ease.out(a)) + UP * math.sin(a * math.pi) * 2
				end, function()
					st.onNet = true
					st.flap = 0.2
					S.say(body, "CIP!", BEAK, 0.5)
				end)
				S.warn(P, 3.2, 0.75, c)
				local function bounce()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.45, function(a)
						local s = math.sin(a * math.pi)
						st.sag = s * (st.h - 4)
						st.hop = math.max(0, math.sin(a * math.pi * 2 - math.pi)) * 2.5
					end)
					S.show("label", P + UP * 8, { tx = "BOING!", c = cN, size = 1 })
					S.hit(u, P, 3.2, 3 * k, { knock = 2, slow = 0.8, fx = item.fx, bag = rec })
				end
				S.seq({
					{ 0.75, bounce },
					{ 1.0, function()
						S.warn(P, 3.2, 0.6, c)
					end },
					{ 1.6, bounce },
					{ 1.8, function()
						if not S.alive(rec) then
							return
						end
						-- il merlo salta sul nodo d'angolo e lo becca
						st.onNet = false
						local b0 = P + UP * (st.h + 0.7)
						local corner = P + side * W / 2 + d * W / 2 + UP * (st.h + 0.6)
						S.anim(0.3, function(a)
							st.bird = b0:Lerp(corner, a) + UP * math.sin(a * math.pi) * 1.5
						end, function()
							S.say(body, "TIC!", BEAK, 0.5)
						end)
						S.warn(P, 3.5, 0.65, c)
					end },
					{ 2.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.25, function(a)
							st.wrap = a
						end)
						S.show("label", P + UP * 7, { tx = "IMPIGLIATO!", c = cN, size = 1.1 })
						local n, list = S.hit(u, P, 3.5, 4 * k, { knock = 1, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "glue", 1.1)
						end
						-- il merlo e' libero e se ne va fischiettando
						st.flap = 1
						S.say(body, "TUTTO TUO!", BEAK, 0.8)
						local b1 = st.bird
						S.anim(0.9, function(a)
							st.bird = b1 + UP * a * 16 - d * a * 12
						end)
						S.warn(P, 3.5, 0.55, c)
					end },
					{ 3.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.3, function(a)
							st.lift = 4 * math.sin(a * math.pi)
						end, function()
							S.show("label", P + UP * 5, { tx = "PLUF!", c = cN, size = 1.1 })
							S.show("smoke", P + UP, { c = Color3.fromRGB(200, 190, 160), n = 6 })
						end)
						S.show("label", P + UP * 9, { tx = "SU!", c = cN, size = 1 })
						S.hit(u, P, 3.5, 5 * k, { knock = 4, up = 30, fx = item.fx, bag = rec })
					end },
					{ 3.45, function()
						for i = 1, 4 do
							S.fade(poles[i], 0.4)
						end
						for i = 1, 6 do
							S.fade(strips[i], 0.4)
						end
						for _, p in ipairs({ net, bundle, body, head, beak, tail }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "rete_antiuccelli")
		end,
	}
end
