-- TUBO AL NEON (stella O, melee): le bastonate rosa che accecano restano. Al primo colpo e poi ogni quattro
-- sopra il nemico si accende un'INSEGNA da negozio fatta di quattro tubi al neon, "APERTO!". Ronza, i tubi
-- si staccano e si ricompongono in una grande FRECCIA che punta giu' su di lui: "QUI!", e sfarfalla
-- "BZZ... BZZ..." (il cerchio e' l'avviso). Poi la freccia si pianta giu' di punta: "ZZAP!", e lo abbaglia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 70, 190)
	local WHITE = Color3.fromRGB(250, 245, 255)

	local function sign(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.neonT = G.now() + 2.9
		local k = S.mul(item)
		local bag = { item = item }
		local c = item.colors[1] or PINK
		local cW = item.colors[2] or WHITE
		local cF = G.fxColor(item.fx, c)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local H = 10
		local L = 2.8
		local function tubeCF(center, axis)
			if math.abs(axis.Y) > 0.99 then
				return CFrame.lookAt(center, center + side) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return CFrame.lookAt(center, center + axis) * CFrame.Angles(0, math.pi / 2, 0)
		end
		-- A: cornice dell'insegna  B: freccia che punta in basso (punta a -3.5)
		local dl = (UP - side).Unit
		local dr = (UP + side).Unit
		local tip = -UP * 3.5
		local A = {
			{ UP * 2, side }, { -UP * 2, side }, { -side * 2.6, UP }, { side * 2.6, UP },
		}
		local B = {
			{ UP * 2.5, UP }, { -UP * 1, UP }, { tip + dl * 2.4, dl }, { tip + dr * 2.4, dr },
		}
		local tubes = {}
		for i = 1, 4 do
			tubes[i] = S.part({ shape = "Cylinder", size = Vector3.new(5.2, 0.55, 0.55), color = c, neon = true, transp = 1, life = L })
		end
		local st = { mix = 0, drop = 0, flick = false }
		S.loop(function(dt, t)
			if not tubes[1].Parent then
				return false
			end
			local C = P + UP * (H - st.drop)
			for i = 1, 4 do
				local a = tubeCF(C + A[i][1], A[i][2])
				local b = tubeCF(C + B[i][1], B[i][2])
				tubes[i].CFrame = a:Lerp(b, st.mix)
				if st.flick then
					tubes[i].Transparency = (math.floor(t * 14 + i) % 3 == 0) and 0.8 or 0
				end
			end
			return u.alive
		end, L)
		for i = 1, 4 do
			G.after((i - 1) * 0.08, function()
				tubes[i].Transparency = 0
			end, "neon accendi")
		end
		S.say(P + UP * (H + 3), "APERTO!", cW, 0.6)
		G.after(0.55, function()
			S.anim(0.35, function(a)
				st.mix = S.ease.back(a)
			end)
			S.show("sparkle", P + UP * H, { c = c, n = 6 })
		end, "neon freccia")
		G.after(0.9, function()
			st.flick = true
			S.say(P + UP * (H + 4), "QUI!", c, 0.7)
			S.show("label", P + UP * (H - 5), { tx = "BZZ... BZZ...", c = cW, size = 0.7 })
			S.warn(P, 3.5, 0.75, cF)
		end, "neon ronzio")
		G.after(1.65, function()
			st.flick = false
			for i = 1, 4 do
				tubes[i].Transparency = 0
			end
			S.anim(0.15, function(a)
				st.drop = (H - 3.5) * a * a
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "ZZAP!", c = c, size = 1.4 })
				S.show("flash", P, { c = c, r = 12 })
				S.show("ring", P + UP * 0.5, { c = c, r = 5 })
				S.hit(u, P, 3.5, 10 * k, { knock = 14, up = 8, stun = 0.4, fx = item.fx, bag = bag })
			end)
		end, "neon picchiata")
		G.after(2.15, function()
			S.show("props", P + UP * 2, { c = c, mode = "cyl", n = 6 })
			for i = 1, 4 do
				S.fade(tubes[i], 0.4)
			end
			S.say(P + UP * 5, "CHIUSO!", cW, 0.5)
		end, "neon fine")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.neonT or 0) then
				return
			end
			sign(ps, item, w)
		end,
	}
end
