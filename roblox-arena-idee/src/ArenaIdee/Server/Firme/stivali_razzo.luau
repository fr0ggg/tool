-- STIVALI RAZZO (stella D, potere): dopo lo scatto normale gli stivali ripartono da soli, senza
-- controllo: "NON SI FERMANO!". Tre scatti a zig-zag che passano sul nemico: prima di ogni scatto
-- si vede la scia del percorso e il cerchio d'arrivo (0,5 s), poi chi e' sulla strada viene travolto.
-- Alla fine gli stivali tossiscono "PUF... PUF...", ti lanciano in aria e atterri di testa in un
-- cespuglio che spunta sotto di te (cerchio verde): le foglie esplodono "SBONK!" su chi e' vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FLAME = Color3.fromRGB(255, 130, 40)
	local LEAF = Color3.fromRGB(70, 170, 60)

	local function runaway(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, FLAME)
		S.say(u.model, "NON SI FERMANO!", c, 1.4)
		S.show("smoke", u, { c = Color3.fromRGB(90, 90, 90), n = 6 })
		local base = S.ground(G.pos(u))
		local t = S.enemy(u, 50)
		local goal = t and S.ground(G.pos(t)) or S.front(u, 24, ps.aim)
		local fwd = G.flatDir(base, goal)
		local side = Vector3.new(-fwd.Z, 0, fwd.X)
		local p1 = S.ground(base:Lerp(goal, 0.45) + side * 8)
		local pts = { [0] = base, p1, S.ground(goal + G.flatDir(p1, goal) * 6), nil }
		pts[3] = S.ground(pts[2] - fwd * 6 - side * 10)
		for i = 1, 3 do
			local t0 = (i - 1) * 0.8
			G.after(t0, function()
				if u.alive then
					S.warn(pts[i], 3, 0.5, c)
					S.fx("line", { from = pts[i - 1] + UP * 0.3, to = pts[i] + UP * 0.3, c = c, w = 0.3 })
				end
			end, "scia")
			G.after(t0 + 0.5, function()
				if not (u.alive and u.root) then
					return
				end
				local a = pts[i - 1] + UP * 3
				local b = pts[i] + UP * 3
				local d = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
				G.motion(u, "dash", d / 0.3, 0.3)
				S.fx("dash", { model = u.model, c = c })
				S.fx("jet", { model = u.model, time = 0.3 })
				local seen = {}
				local prev = a
				S.anim(0.3, function(x)
					local q = a:Lerp(b, x)
					S.sweep(u, prev, q, 2.5, 6 * k, { knock = 45, fx = item.fx, bag = bag }, seen)
					prev = q
				end)
			end, "zig-zag")
		end
		-- finale: atterraggio di testa nel cespuglio
		S.seq({
			{ 2.5, function()
				if not (u.alive and u.root) then
					return
				end
				S.say(u.model, "PUF... PUF...", Color3.fromRGB(150, 150, 150), 0.9)
				G.motion(u, "impulse", UP * 45)
				local land = S.ground(G.pos(u))
				S.warn(land, 5, 0.7, LEAF)
				local bush = {}
				for j = 1, 3 do
					local off = Vector3.new(math.cos(j * 2.1), 0, math.sin(j * 2.1)) * 1.2
					bush[j] = S.part({ size = Vector3.new(2.6, 2.6, 2.6), shape = "Ball", color = LEAF, mat = "Grass", life = 2.6, cf = CFrame.new(land + off + UP * 0.8) })
				end
				G.after(0.7, function()
					if not u.alive then
						return
					end
					S.boom(u, land + UP, 5, 8 * k, { knock = 40, c = LEAF, bag = bag })
					S.show("props", land + UP * 2, { mode = "wedge", c = LEAF, n = 12, size = 0.4 })
					S.show("label", land + UP * 4, { tx = "SBONK!", c = LEAF })
					S.say(land + UP * 3, "CHE ATTERRAGGIO...", Color3.new(1, 1, 1), 1)
					for j = 1, 3 do
						S.fade(bush[j], 1)
					end
				end, "cespuglio")
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.35, function()
				runaway(ps, item)
			end, "stivali")
		end,
	}
end
