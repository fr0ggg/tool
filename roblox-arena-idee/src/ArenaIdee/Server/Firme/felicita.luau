-- FELICITA' (stella R, aura): la tua allegria contagiosa cura te e chi ti sta vicino, come sempre. In piu'
-- sei cosi' felice che ti metti a BALLARE, e la terra balla con te: sotto il nemico il pavimento diventa
-- un TELO ELASTICO rosa col bordo arcobaleno (il cerchio e' l'avviso). A ogni tuo pestone, "PUM!", una
-- gobba corre sottoterra da te fino a lui e il telo lo fa saltellare: "BOING!", "BOING!". Al gran finale,
-- "TRALALA'... HOP!", la gobba piu' grossa arriva, il telo si tende fino in fondo e lo spara in cielo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUN = Color3.fromRGB(255, 215, 60)
	local PINK = Color3.fromRGB(255, 130, 180)
	local RIM = {
		Color3.fromRGB(255, 90, 90), Color3.fromRGB(255, 160, 60), Color3.fromRGB(255, 225, 70), Color3.fromRGB(110, 210, 100),
		Color3.fromRGB(80, 170, 255), Color3.fromRGB(130, 100, 240), Color3.fromRGB(200, 110, 240), Color3.fromRGB(255, 120, 200),
	}
	local R = 4.2

	local function joy(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 16))
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SUN
		local cP = item.colors[2] or PINK
		local c = G.fxColor(item.fx, cP)
		local L = 3.2
		local mem = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.5, 0.5), color = cP, mat = "Fabric", life = L })
		local rim = {}
		for i = 1, #RIM do
			rim[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = RIM[i], life = L })
		end
		local bump = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = Color3.fromRGB(150, 120, 90), mat = "Ground", transp = 1, life = L })
		local st = { r = 0.1, dip = 0 }
		S.loop(function(dt, t)
			if not mem.Parent then
				return false
			end
			local d = st.r * 2
			mem.Size = Vector3.new(0.3, d, d)
			mem.CFrame = CFrame.new(P + UP * (0.15 - st.dip)) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, #RIM do
				local a = i * 2 * math.pi / #RIM + t * 0.6
				rim[i].CFrame = CFrame.new(P + Vector3.new(math.cos(a) * st.r, 0.4 - st.dip * 0.3, math.sin(a) * st.r))
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			st.r = 0.1 + (R - 0.1) * S.ease.back(a)
		end)
		S.say(u.model, "CHE FELICITA'!", cS, 0.8)
		S.warn(P, R, 1.4, c)
		-- un pestone: anello ai tuoi piedi, la gobba corre fino al telo, il telo rimbalza
		local function stomp(word, big, travel, dmg, up)
			if not u.alive then
				return
			end
			local A = S.ground(G.pos(u))
			S.show("label", A + UP * 6, { tx = word, c = cS, size = big and 1.3 or 0.9 })
			S.show("ring", A + UP * 0.3, { c = cS, r = big and 4 or 2.5 })
			bump.Transparency = 0
			bump.Size = Vector3.new(2.4, 2.4, 2.4) * (big and 1.5 or 1)
			S.anim(travel, function(a)
				bump.CFrame = CFrame.new(A:Lerp(P, a) + UP * (math.sin(a * math.pi * 6) * 0.15 - 0.6))
			end, function()
				bump.Transparency = 1
				if not u.alive then
					return
				end
				S.anim(0.12, function(a)
					st.dip = (big and 1.4 or 0.8) * a
				end, function()
					S.anim(0.25, function(a)
						st.dip = (big and 1.4 or 0.8) * (1 - S.ease.elastic(a))
					end)
					S.show("label", P + UP * (big and 8 or 5), { tx = big and "HOP!" or "BOING!", c = cP, size = big and 1.5 or 1 })
					S.hit(u, P, R, dmg, { knock = big and 10 or 3, up = up, fx = item.fx, bag = bag })
					if big then
						S.show("confetti", P + UP * 4, { c = cS, c2 = cP, n = 14 })
					end
				end)
			end)
		end
		S.seq({
			{ 0.3, function()
				stomp("PUM!", false, 0.4, 3 * k, 10)
			end },
			{ 0.8, function()
				stomp("PUM!", false, 0.4, 3 * k, 14)
			end },
			{ 1.25, function()
				S.say(u.model, "TRALALA'...", cS, 0.6)
				S.warn(P, R + 0.4, 0.8, c)
			end },
			{ 1.45, function()
				stomp("PUM PUM!", true, 0.45, 9 * k, 28)
			end },
			{ 2.55, function()
				S.anim(0.35, function(a)
					st.r = R * (1 - a) + 0.1
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				joy(ps, item)
			end, "felicita")
		end,
	}
end
