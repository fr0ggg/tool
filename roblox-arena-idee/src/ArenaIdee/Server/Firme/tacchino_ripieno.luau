-- TACCHINO RIPIENO (stella T, summon): l'arrosto della festa, cosi' profumato che i nemici non resistono e lo
-- assaltano, resta. Ma e' un piatto di cartone animato: un arrosto dorato su un vassoio d'argento, con le
-- cosce coi fiocchetti di carta, le erbette e la ciotolina di salsa di mirtilli. Ogni tanto la ciotolina
-- si rovescia, "MIRTILLI ROSSI!": le palline rosse rotolano fino al nemico e gli fanno un cerchio attorno
-- (l'avviso), lui ci scivola sopra; poi "TUTTI A TAVOLA!", i mirtilli tornano di corsa al vassoio e se lo
-- trascinano dietro fin davanti all'arrosto, che fa l'inchino: "TA-DAAN!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local ROAST = Color3.fromRGB(190, 115, 50)
	local PAPER = Color3.fromRGB(250, 250, 250)
	local HERB = Color3.fromRGB(80, 150, 60)
	local BERRY = Color3.fromRGB(190, 25, 50)
	local NB = 8

	-- l'arrosto: il modello dell'uccello resta invisibile e al suo posto si vede il piatto
	local function dish(u, rec)
		local item = rec.item
		local L = math.max(1, (rec.expires or G.now() + 15) - G.now())
		for _, p in ipairs(u.model:GetDescendants()) do
			if p:IsA("BasePart") then
				p.Transparency = 1
			end
		end
		local cR = item.colors[1] or ROAST
		local parts = {
			{ S.part({ shape = "Cylinder", size = Vector3.new(0.4, 7.5, 7.5), color = SILVER, mat = "Metal", life = L }), CFrame.new(0, 0.2, 0) * CFrame.Angles(0, 0, math.pi / 2) },
			{ S.part({ shape = "Ball", size = Vector3.new(4.4, 2.8, 3.4), color = cR, life = L }), CFrame.new(0, 1.6, 0) },
			{ S.part({ shape = "Cylinder", size = Vector3.new(1.8, 1, 1), color = cR, life = L }), CFrame.new(1.2, 1.4, -2) * CFrame.Angles(0, 1.2, 0) },
			{ S.part({ shape = "Cylinder", size = Vector3.new(1.8, 1, 1), color = cR, life = L }), CFrame.new(-1.2, 1.4, -2) * CFrame.Angles(0, 1.9, 0) },
			{ S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = PAPER, life = L }), CFrame.new(1.5, 1.5, -2.9) },
			{ S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = PAPER, life = L }), CFrame.new(-1.5, 1.5, -2.9) },
			{ S.part({ shape = "Ball", size = Vector3.new(1, 0.6, 1), color = HERB, life = L }), CFrame.new(2.6, 0.6, 1.2) },
			{ S.part({ shape = "Ball", size = Vector3.new(1, 0.6, 1), color = HERB, life = L }), CFrame.new(-2.6, 0.6, 1) },
			{ S.part({ shape = "Cylinder", size = Vector3.new(0.7, 1.5, 1.5), color = BERRY, life = L }), CFrame.new(0, 0.7, 2.7) * CFrame.Angles(0, 0, math.pi / 2) },
		}
		S.loop(function()
			if not (S.alive(rec) and u.alive) then
				for _, q in ipairs(parts) do
					S.fade(q[1], 0.3)
				end
				return false
			end
			local face = u.facing or Vector3.new(0, 0, -1)
			local base = S.face(S.ground(G.pos(u)) + UP * (u.bow or 0), face)
			for _, q in ipairs(parts) do
				q[1].CFrame = base * q[2]
			end
			return true
		end, L)
	end

	local function berries(me, t, rec)
		if not (t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, BERRY)
		local P = S.ground(t.pos or G.pos(t))
		local R = S.ground(G.pos(me))
		local d = G.flatDir(R, P)
		local L = 2.8
		local bs = {}
		for i = 1, NB do
			bs[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = BERRY, life = L })
		end
		local st = { a = 0, back = 0 }
		S.loop(function(dt, tt)
			if not bs[1].Parent then
				return false
			end
			for i = 1, NB do
				local an = i * math.pi * 2 / NB + st.a * 2
				local ring = P + Vector3.new(math.cos(an), 0, math.sin(an)) * 3.6
				local from = R + d * 2.5
				local x = (st.back > 0) and ring:Lerp(from, st.back) or from:Lerp(ring, st.a)
				bs[i].CFrame = CFrame.new(x + UP * (0.55 + math.abs(math.sin(tt * 12 + i)) * 0.4))
			end
			return S.alive(rec)
		end, L)
		S.say(me.model, "MIRTILLI ROSSI!", BERRY, 0.7)
		S.anim(0.5, function(a)
			st.a = S.ease.out(a)
		end)
		S.warn(P, 4.5, 0.8, c)
		S.seq({
			{ 0.8, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 5, { tx = "SCIVOLA!", c = BERRY, size = 1 })
				S.hit(me, P, 4.5, 3 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = rec })
				S.say(me.model, "TUTTI A TAVOLA!", PAPER, 0.7)
				S.warn(P, 4.5, 0.6, c)
			end },
			{ 1.4, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.anim(0.45, function(a)
					st.back = math.max(0.01, a)
				end)
				-- la spinta parte da dietro di lui: lo porta verso l'arrosto
				S.hit(me, P + d * 4, 6, 5 * k, { knock = 26, up = 6, fx = item.fx, bag = rec })
			end },
			{ 2.0, function()
				S.anim(0.4, function(a)
					me.bow = -0.6 * math.sin(a * math.pi)
				end)
				S.show("label", R + UP * 5, { tx = "TA-DAAN!", c = PAPER, size = 1.2 })
				S.show("sparkle", R + UP * 2, { c = item.colors[2] or ROAST, n = 6 })
				for i = 1, NB do
					S.fade(bs[i], 0.3)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if u.model then
				pcall(dish, u, rec)
			end
			u.special = {
				every = 6,
				range = 30,
				pause = 2,
				fn = function(me, t)
					return berries(me, t, rec)
				end,
			}
		end,
	}
end
