-- PALETTA DA SPIAGGIA (stella T, melee): le due palettate rapide con la sabbia nelle scarpe restano. Al primo
-- colpo e poi ogni quattro la paletta corre da sola sulla sabbia e scava una PISTA PER LE BIGLIE tutta curve,
-- da te fino ai piedi del nemico: "PISTA!" (la pista e il cerchio sono l'avviso). Tre biglie giganti partono
-- in gara, "VIA!", e sfrecciano lungo le curve: la rossa e la blu arrivano per prime, "TOC! TOC!", poi la
-- grossa biglia dorata fa il sorpasso finale e lo travolge: "TRAGUARDO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 210, 40)
	local BLUE = Color3.fromRGB(40, 110, 230)
	local SAND = Color3.fromRGB(205, 175, 120)
	local RED = Color3.fromRGB(230, 50, 60)
	local GOLD = Color3.fromRGB(255, 190, 50)
	local NT = 8

	local function track(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[1] or YELLOW
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, cY)
		local P = S.ground(G.pos(e))
		local A = S.ground(G.pos(u))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		A = A + d * 2.5
		local function at(a)
			return A:Lerp(P, a) + side * math.sin(a * math.pi * 2) * 2.5 + UP * 0.15
		end
		local L = 3
		local segs = {}
		for i = 1, NT do
			local a, b = at((i - 1) / NT), at(i / NT)
			local v = b - a
			segs[i] = S.part({ size = Vector3.new(1.4, 0.12, v.Magnitude + 0.4), cf = CFrame.lookAt((a + b) / 2, b, UP), color = SAND:Lerp(Color3.new(0.4, 0.3, 0.2), 0.3), mat = "Sand", transp = 1, life = L })
		end
		local blade = S.part({ size = Vector3.new(1.2, 0.15, 1.4), color = cY, life = L })
		local handle = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.3, 0.3), color = cB, life = L })
		local st = { dig = 0, on = true }
		S.loop(function(dt, t)
			if not (st.on and blade.Parent) then
				return false
			end
			local a = math.min(st.dig, 1)
			local p = at(a)
			local nx = at(math.min(a + 0.05, 1))
			local fwd = G.flatDir(p, nx)
			if fwd.Magnitude < 0.1 then
				fwd = d
			end
			local cf = CFrame.lookAt(p + UP * 0.4, p + UP * 0.4 + fwd) * CFrame.Angles(0.5 + math.sin(t * 25) * 0.35, 0, 0)
			blade.CFrame = cf
			handle.CFrame = cf * CFrame.new(0, 0, 1.9) * CFrame.Angles(0, math.pi / 2, 0)
			for i = 1, NT do
				if st.dig * NT >= i - 0.5 then
					segs[i].Transparency = 0
				end
			end
			return true
		end, L)
		S.say(blade, "SCAV SCAV!", cY, 0.6)
		S.anim(0.55, function(a)
			st.dig = a
		end)
		S.warn(P, 3.5, 1.5, c)
		S.seq({
			{ 0.6, function()
				S.show("label", P + UP * 5, { tx = "PISTA!", c = cY, size = 0.9 })
				S.fade(blade, 0.3)
				S.fade(handle, 0.3)
			end },
			{ 0.8, function()
				S.say(A + UP * 4, "VIA!", cB, 0.6)
				S.show("count", A + UP * 3, { n = 3, tx = "VIA!", dur = 0.3 })
			end },
			{ 1.2, function()
				S.warn(P, 3.8, 0.85, c)
			end },
		})
		local runs = { { 0.85, 0.62, RED, 1.2, 2, "TOC!" }, { 0.95, 0.65, cB, 1.2, 2, "TOC!" }, { 1.0, 0.95, GOLD, 2.2, 9, "TRAGUARDO!" } }
		for n = 1, 3 do
			local r = runs[n]
			G.after(r[1], function()
				if not u.alive then
					return
				end
				local ball = S.part({ shape = "Ball", size = Vector3.new(r[4], r[4], r[4]), color = r[3], mat = "Glass", transp = 0.15, life = r[2] + 0.6 })
				S.anim(r[2], function(a)
					local q = (n == 3) and a * a or a
					if ball.Parent then
						ball.CFrame = CFrame.new(at(q) + UP * (r[4] / 2)) * CFrame.Angles(a * 20, 0, 0)
					end
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * (4 + n), { tx = r[6], c = r[3], size = (n == 3) and 1.3 or 0.7 })
					if n == 3 then
						S.show("props", P + UP, { mode = "ball", c = SAND, n = 8, size = 0.4 })
						S.hit(u, P, 3.8, r[5] * k, { knock = 30, up = 12, fx = item.fx, bag = bag })
					else
						S.hit(u, P, 3.5, r[5] * k, { knock = 5, slow = 0.8, fx = item.fx, bag = bag })
					end
					S.fade(ball, 0.3)
				end)
			end, "paletta biglia")
		end
		G.after(2.4, function()
			st.on = false
			for i = 1, NT do
				S.fade(segs[i], 0.4)
			end
		end, "paletta fine")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.pistaT or 0) then
				return
			end
			w.pistaT = G.now() + 2.8
			G.after(0.1, function()
				track(ps, item)
			end, "paletta")
		end,
	}
end
