-- OK (stella T, buff): un pollice in su e un pizzico di vita, come sempre. In piu' accanto al nemico sale da
-- terra una MANONA verde che fa il segno dell'OK e ci guarda attraverso come con una lente: "MMH... VEDIAMO...".
-- Il cerchietto fatto da pollice e indice lo inquadra e si stringe un po' (il cerchio a terra e' l'avviso),
-- poi... "OK!": l'indice scatta fuori in una SCHICCHERA gigante e lo fa ruzzolare via. Per finire la mano
-- chiude il pugno e alza il pollice soddisfatta: "TUTTO OK!", tra le stelline.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(90, 200, 90)
	local NR = 7

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GREEN
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.6
		-- la mano sta a lato (side); il cerchietto e' verso il nemico (-side)
		local palm = S.part({ size = Vector3.new(2.6, 3, 1.2), color = cG, mat = "Fabric", life = L })
		local cuff = S.part({ size = Vector3.new(3, 1.2, 1.6), color = Color3.fromRGB(245, 245, 245), mat = "Fabric", life = L })
		local fing = {}
		for i = 1, 3 do
			fing[i] = S.part({ size = Vector3.new(0.75, 2.4, 0.75), color = cG, mat = "Fabric", life = L })
		end
		local ring = {}
		for i = 1, NR do
			ring[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cG, mat = "Fabric", life = L })
		end
		-- st.o = centro del palmo; st.fist = 0 dita su, 1 pugno; st.flick = 0 cerchietto, 1 indice teso;
		-- st.thumb = 1 pollice in su
		local st = { o = P + side * 5.5 - UP * 5, rr = 1.9, fist = 0, flick = 0, thumb = 0 }
		S.loop(function()
			if not palm.Parent then
				return false
			end
			local o = st.o
			local tw = -side
			local cf = CFrame.fromMatrix(o, tw, UP)
			palm.CFrame = cf
			cuff.CFrame = cf * CFrame.new(0, -2.1, 0)
			for i = 1, 3 do
				local base = o + UP * 1.5 + d * ((i - 2) * 0.85) + side * 0.6
				local v = UP:Lerp(side, st.fist)
				fing[i].CFrame = CFrame.fromMatrix(base + v * 1.1, d, v)
			end
			-- cerchietto davanti al palmo, nel piano (side, su): visto da te inquadra il nemico
			local rc = o + tw * (1.3 + st.rr) + UP * 0.6
			for i = 1, NR do
				local th = (i - 1) * 2 * math.pi / NR
				local p0 = rc + (tw * math.cos(th) + UP * math.sin(th)) * st.rr
				local p1 = o + tw * (1.3 + i * 0.95) + UP * 0.9
				local p2 = o + UP * (1.8 + i * 0.6) + side * 0.3
				ring[i].CFrame = CFrame.new(p0:Lerp(p1, st.flick):Lerp(p2, st.thumb))
			end
			return u.alive
		end, L)
		local up0 = st.o
		S.anim(0.4, function(a)
			st.o = up0 + UP * 7.5 * S.ease.back(a)
		end)
		S.say(P + UP * 7, "MMH... VEDIAMO...", cG, 1)
		S.seq({
			{ 0.5, function()
				S.warn(P, 3.2, 1.1, c)
				local from = st.o
				S.anim(0.5, function(a)
					st.o = from + UP * math.sin(a * math.pi * 2) * 0.5
				end)
			end },
			{ 1.1, function()
				S.anim(0.25, function(a)
					st.rr = 1.9 - 0.7 * a
				end)
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "OK!", c = cG, size = 1.4 })
				S.anim(0.12, function(a)
					st.flick = a
				end)
				S.hit(u, P + side * 2, 3.4, 10 * k, { knock = 34, up = 12, stun = 0.5, fx = item.fx, bag = bag })
			end },
			{ 2.1, function()
				S.anim(0.35, function(a)
					st.flick = 1 - a
					st.thumb = a
					st.fist = a
				end)
			end },
			{ 2.5, function()
				S.say(st.o + UP * 6, "TUTTO OK!", cG, 0.9)
				S.show("sparkle", st.o + UP * 4, { c = cG, n = 12 })
			end },
			{ 3.2, function()
				palm.Parent = palm.Parent
				S.fade(palm, 0.3)
				S.fade(cuff, 0.3)
				for i = 1, 3 do
					S.fade(fing[i], 0.3)
				end
				for i = 1, NR do
					S.fade(ring[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "ok")
		end,
	}
end
