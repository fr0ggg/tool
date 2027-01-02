-- MAGLIONE DI NATALE (stella S, buff): il maglione brutto ma caldissimo ti protegge, come sempre. In piu' il
-- suo MOTIVO A QUADRETTINI prende vita: tredici punti di lana rossi, verdi e bianchi si staccano e marciano
-- a zig-zag fino al nemico ("MOTIVO A ZIG-ZAG!"), poi sotto di lui si ricompongono in un grande FIOCCO DI
-- NEVE a pixel (il cerchio e' l'avviso) e saltano su uno dopo l'altro: "PUNTO! PUNTO! PUNTO!". Per finire i
-- quadrettini si alzano in piedi e diventano una MUFFOLA gigante che gli molla una manata: "BATTI CINQUE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(210, 40, 50)
	local GREEN = Color3.fromRGB(40, 150, 70)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local N = 13
	local GS = 1.3
	-- fiocco di neve (x, z) e muffola (x, y), in quadretti
	local FLAKE = { { 0, 0 }, { 1, 0 }, { 2, 0 }, { -1, 0 }, { -2, 0 }, { 0, 1 }, { 0, 2 }, { 0, -1 }, { 0, -2 }, { 1, 1 }, { -1, 1 }, { 1, -1 }, { -1, -1 } }
	local MITT = { { 0, 0 }, { -1, 1 }, { 0, 1 }, { 1, 1 }, { -1, 2 }, { 0, 2 }, { 1, 2 }, { -1, 3 }, { 0, 3 }, { 1, 3 }, { -1, 4 }, { 0, 4 }, { 2, 2 } }

	local function go(ps, item)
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
		local cR = item.colors[1] or RED
		local cG = item.colors[2] or GREEN
		local cW = item.colors[3] or WHITE
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local U = S.ground(G.pos(u))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local px = {}
		local cols = { cR, cG, cW }
		for i = 1, N do
			px[i] = S.part({ size = Vector3.new(GS, 0.5, GS), color = cols[(i % 3) + 1], mat = "Fabric", life = L })
		end
		-- mode: 1 = marcia a zig-zag, 2 = fiocco, 3 = muffola; m = passaggio 0..1 verso il modo dopo
		local st = { mode = 1, m = 0, walk = 0, wave = -1, rot = 0, slap = 0 }
		local function zig(i, t)
			local base = U:Lerp(P, st.walk)
			local z = (i % 2 == 0) and 0.7 or -0.7
			return base + side * ((i - 7) * 0.9) + d * z + UP * (0.4 + math.abs(math.sin(t * 10 + i)) * 0.6)
		end
		local function flake(i)
			local f = FLAKE[i]
			local x, z = f[1] * GS, f[2] * GS
			local ca, sa = math.cos(st.rot), math.sin(st.rot)
			local lift = math.max(0, 1 - math.abs(st.wave - math.abs(f[1]) - math.abs(f[2]))) * 2.5
			return P + side * (x * ca - z * sa) + d * (x * sa + z * ca) + UP * (0.3 + lift)
		end
		local function mitt(i)
			local f = MITT[i]
			local off = 5.5 - 7 * st.slap
			return P + side * off + d * (f[1] * GS) + UP * (1 + f[2] * GS)
		end
		S.loop(function(dt, t)
			if not px[1].Parent then
				return false
			end
			for i = 1, N do
				local a, b, cf
				if st.mode == 1 then
					a, b = zig(i, t), flake(i)
					cf = CFrame.new(a:Lerp(b, st.m))
				elseif st.mode == 2 then
					a, b = flake(i), mitt(i)
					local p = a:Lerp(b, st.m)
					cf = CFrame.new(p) * CFrame.Angles(0, 0, 0) * CFrame.fromAxisAngle(d, st.m * math.pi / 2)
				else
					cf = CFrame.new(mitt(i)) * CFrame.fromAxisAngle(d, math.pi / 2)
				end
				px[i].CFrame = cf
			end
			return u.alive
		end, L)
		S.say(px[7], "MOTIVO A ZIG-ZAG!", cG, 0.7)
		S.anim(0.6, function(a)
			st.walk = a
		end)
		S.seq({
			{ 0.6, function()
				S.warn(P, 4.5, 0.8, c)
				S.anim(0.3, function(a)
					st.m = S.ease.out(a)
				end, function()
					st.mode = 2
					st.m = 0
				end)
			end },
			{ 1.1, function()
				S.anim(0.4, function(a)
					st.wave = 3.5 * a - 0.5
				end)
			end },
			{ 1.4, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "PUNTO! PUNTO! PUNTO!", c = cW, size = 1 })
				S.hit(u, P, 4.5, 6 * k, { knock = 6, up = 14, fx = item.fx, bag = bag })
			end },
			{ 1.55, function()
				st.wave = -1
				S.anim(0.4, function(a)
					st.rot = a * math.pi
				end)
				S.warn(P, 5, 0.85, cR)
				S.say(P + UP * 6, "E ORA...", cR, 0.5)
			end },
			{ 1.95, function()
				S.anim(0.3, function(a)
					st.m = S.ease.inOut(a)
				end, function()
					st.mode = 3
				end)
			end },
			{ 2.3, function()
				S.anim(0.18, function(a)
					st.slap = S.ease.out(a)
				end)
			end },
			{ 2.42, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "BATTI CINQUE!", c = cR, size = 1.3 })
				S.fx("poof", { c = cW, pos = P + UP * 2, r = 4 })
				local _, list = S.hit(u, P, 5, 9 * k, { knock = 30, up = 8, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1, 1, u)
				end
			end },
			{ 2.8, function()
				for i = 1, N do
					S.fade(px[i], 0.4)
				end
				S.say(u.root, "CHE CALDUCCIO!", cG, 0.6)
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
				go(ps, item)
			end, "maglione natale")
		end,
	}
end
