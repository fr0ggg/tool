-- TUTA DA LAVORO (stella T, buff): ti tiri su le maniche e diventi piu' resistente e piu' forte, come
-- sempre. In piu' accanto al nemico atterra una SALOPETTE blu gigante, vuota, che sta in piedi da sola:
-- "AL LAVORO!". Una bretella si allunga come un elastico, gli passa dietro e si tende, "TIIIRA..." (il
-- cerchio e' l'avviso)... "STAC!": schiocca indietro e lo sbatte verso la salopette. Poi tocca all'altra
-- bretella: "STOC!", e lui vola in alto. La salopette si sistema soddisfatta: "PRONTA PER IL TURNO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(50, 90, 170)
	local DARKB = Color3.fromRGB(30, 50, 105)
	local BRASS = Color3.fromRGB(240, 200, 70)

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or BLUE
		local c2 = item.colors[2] or DARKB
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 170, 60))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local O = P + side * 5.5
		local L = 3.6
		-- pezzi della salopette: { parte, offset rispetto alla base (lungo d, su, lungo side) }
		local bits = {
			{ S.part({ size = Vector3.new(1.3, 3.4, 1.3), color = c1, mat = "Fabric", life = L }), Vector3.new(-0.8, 1.7, 0) },
			{ S.part({ size = Vector3.new(1.3, 3.4, 1.3), color = c1, mat = "Fabric", life = L }), Vector3.new(0.8, 1.7, 0) },
			{ S.part({ size = Vector3.new(3.1, 1.4, 1.5), color = c1, mat = "Fabric", life = L }), Vector3.new(0, 4, 0) },
			{ S.part({ size = Vector3.new(2.6, 2.6, 0.7), color = c1, mat = "Fabric", life = L }), Vector3.new(0, 6, -0.3) },
			{ S.part({ size = Vector3.new(1.2, 0.9, 0.12), color = c2, mat = "Fabric", life = L }), Vector3.new(0, 5.8, -0.7) },
			{ S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = BRASS, mat = "Metal", life = L }), Vector3.new(-1, 7, -0.7) },
			{ S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = BRASS, mat = "Metal", life = L }), Vector3.new(1, 7, -0.7) },
		}
		local straps = {
			S.part({ size = Vector3.new(0.55, 0.15, 1), color = c2, mat = "Fabric", life = L }),
			S.part({ size = Vector3.new(0.55, 0.15, 1), color = c2, mat = "Fabric", life = L }),
		}
		-- drop = caduta dall'alto, bob = saltello, pull[i] = 0 a riposo .. 1 tesa dietro al nemico
		local st = { drop = 9, bob = 0, pull = { 0, 0 } }
		local function base()
			return O + UP * (st.drop + st.bob)
		end
		local function anchor(i)
			return base() + d * ((i == 1) and -1 or 1) + UP * 7 - side * 0.4
		end
		S.loop(function()
			if not straps[1].Parent then
				return false
			end
			local F = CFrame.fromMatrix(base(), d, UP, side)
			for i = 1, #bits do
				local o = bits[i][2]
				bits[i][1].CFrame = F * CFrame.new(o.X, o.Y, o.Z)
			end
			for i = 1, 2 do
				local a = anchor(i)
				local rest = a + side * 1.4 - UP * 2.2
				local far = P - side * 2.5 + UP * 3 + d * ((i == 1) and -0.8 or 0.8)
				local T = rest:Lerp(far, st.pull[i])
				local v = T - a
				straps[i].Size = Vector3.new(0.55, 0.15, math.max(0.3, v.Magnitude))
				straps[i].CFrame = CFrame.lookAt(a + v / 2, T)
			end
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.drop = 9 * (1 - S.ease.bounce(a))
		end, function()
			S.fx("thud", { pos = O, r = 3 })
		end)
		S.say(O + UP * 9, "AL LAVORO!", c1, 0.7)
		local function stretch(i, t)
			S.anim(t, function(a)
				st.pull[i] = S.ease.out(a)
			end)
		end
		local function snap(i)
			S.anim(0.1, function(a)
				st.pull[i] = 1 - a
			end)
		end
		S.seq({
			{ 0.4, function()
				stretch(1, 0.45)
				S.say(O + UP * 10, "TIIIRA...", c2, 0.8)
				S.warn(P, 3.5, 1.0, c)
			end },
			{ 1.4, function()
				if not u.alive then
					return
				end
				snap(1)
				S.show("label", P + UP * 5, { tx = "STAC!", c = c1, size = 1.1 })
				-- centro oltre il nemico: la spinta lo porta verso la salopette
				S.hit(u, P - side * 3, 5.5, 6 * k, { knock = 22, bag = bag })
			end },
			{ 1.6, function()
				stretch(2, 0.35)
				S.warn(P, 3.5, 0.8, c)
			end },
			{ 2.4, function()
				if not u.alive then
					return
				end
				snap(2)
				S.show("label", P + UP * 6, { tx = "STOC!", c = c2, size = 1.3 })
				S.hit(u, P - side * 3, 5.5, 8 * k, { knock = 10, up = 30, fx = item.fx, bag = bag })
			end },
			{ 2.7, function()
				S.anim(0.35, function(a)
					st.bob = 1.5 * 4 * a * (1 - a)
				end)
				S.say(O + UP * 9, "PRONTA PER IL TURNO!", c1, 0.6)
			end },
			{ 3.25, function()
				for i = 1, #bits do
					S.fade(bits[i][1], 0.3)
				end
				S.fade(straps[1], 0.3)
				S.fade(straps[2], 0.3)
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
			end, "tuta da lavoro")
		end,
	}
end
