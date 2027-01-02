-- MARMITTA (stella I, shoot): gli sbuffi di fumo nero restano. Al primo colpo e poi ogni quarto la
-- marmitta singhiozza "PUT... PUT... PUT...": tre ciambelle di fumo nero galleggiano piano fino al nemico
-- e gli cadono attorno una sopra l'altra come al tiro agli anelli (cerchio d'avviso). Poi "BANG!": un
-- ritorno di fiamma accende gli anelli, che si stringono addosso a lui in tre cerchi di fuoco.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SOOT = Color3.fromRGB(40, 38, 42)
	local FIRE = Color3.fromRGB(255, 120, 30)
	local N = 7

	local function hiccup(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, FIRE)
		local smoke = item.colors[1] or SOOT
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local RR = 3 * sz
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local O = G.pos(u) + d * 2 + UP * 0.5
		local rings = {}
		for j = 1, 3 do
			local ring = { c = O, r = 0.6, balls = {} }
			for i = 1, N do
				ring.balls[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1) * sz, color = smoke, transp = 0.25, life = 2.9, shadow = false })
			end
			rings[j] = ring
		end
		local function draw(ring, spin)
			for i = 1, N do
				local b = ring.balls[i]
				if b.Parent then
					local a = spin + (i - 1) * math.pi * 2 / N
					b.CFrame = CFrame.new(ring.c + Vector3.new(math.cos(a), 0, math.sin(a)) * ring.r)
				end
			end
		end
		local hidden = Vector3.new(0, -50, 0)
		for j = 1, 3 do
			rings[j].c = O + hidden
			draw(rings[j], 0)
		end
		S.loop(function(dt, t)
			if not rings[1].balls[1].Parent then
				return false
			end
			for j = 1, 3 do
				draw(rings[j], t * (1.5 + j))
			end
			return t < 2.8
		end, 2.9)
		for j = 1, 3 do
			G.after((j - 1) * 0.25, function()
				if not u.alive then
					return
				end
				local ring = rings[j]
				local top = P + UP * (7 + j)
				local land = P + UP * (0.3 + (j - 1) * 0.9)
				S.say(O + UP * 2, "PUT...", smoke, 0.3)
				S.show("smoke", O, { c = smoke, n = 3 })
				S.anim(0.7, function(a)
					ring.c = O:Lerp(top, a) + UP * (2 * math.sin(a * math.pi))
					ring.r = 0.6 + (RR - 0.6) * a
				end, function()
					S.anim(0.25, function(a)
						ring.c = top:Lerp(land, S.ease.bounce(a))
					end)
				end)
			end, "marmitta anello")
		end
		G.after(0.45, function()
			if u.alive then
				S.warn(P, RR + 0.5, 1.15, c)
			end
		end, "marmitta avviso")
		G.after(1.6, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 6, { tx = "BANG!", c = c, size = 1.4 })
			S.fx("muzzle", { c = c, pos = O })
			for j = 1, 3 do
				local ring = rings[j]
				for i = 1, N do
					local b = ring.balls[i]
					if b.Parent then
						b.Color = c
						b.Material = Enum.Material.Neon
						b.Transparency = 0.1
					end
				end
				S.anim(0.3, function(a)
					ring.r = RR - (RR - 0.9) * a
				end)
			end
			S.hit(u, P, RR + 0.5, 8 * k, { knock = 6, burn = 1.5, fx = item.fx, bag = w })
			S.show("sparkle", P + UP * 1.5, { c = c, n = 10 })
			G.after(0.5, function()
				for j = 1, 3 do
					for i = 1, N do
						S.fade(rings[j].balls[i], 0.4)
					end
				end
				S.show("smoke", P + UP, { c = smoke, n = 6 })
			end, "marmitta fumo")
		end, "marmitta botto")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			hiccup(ps, item, w)
		end,
	}
end
