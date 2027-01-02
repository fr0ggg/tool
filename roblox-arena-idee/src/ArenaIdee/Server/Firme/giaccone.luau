-- GIACCONE (stella Q, buff): imbottito come un marshmallow, prendi meta' dei danni come sempre. In piu' le
-- tre CIAMBELLE IMBOTTITE del giaccone si staccano una alla volta e rotolano per terra fino al nemico
-- ("ROTOLA!"): si impilano attorno a lui una sopra l'altra finche' resta incastrato fino al collo, "TROPPO
-- IMBOTTITO!". Poi si gonfiano, "PFFF...", le cuciture saltano e "PUFF!": una nuvola di piumino lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 50, 50)
	local DARK = Color3.fromRGB(40, 40, 45)
	local WHITE = Color3.fromRGB(250, 250, 250)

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
		local sz = math.clamp(item.size or 1, 0.8, 1.3)
		local c1 = item.colors[1] or RED
		local c2 = item.colors[2] or DARK
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3
		local rings = {}
		S.say(u.root, "ROTOLA!", c1, 0.8)
		S.warn(P, 3.5, 1.6, c)
		for i = 1, 3 do
			G.after((i - 1) * 0.35, function()
				if not u.alive then
					return
				end
				local R = (5.4 - i * 0.5) * sz
				local ring = S.part({ shape = "Cylinder", size = Vector3.new(1.3 * sz, R, R), color = (i == 2) and c2 or c1, mat = "Fabric", life = L - (i - 1) * 0.35 })
				local seam = S.part({ shape = "Cylinder", size = Vector3.new(1.4 * sz, R * 0.55, R * 0.55), color = c2, mat = "Fabric", life = L - (i - 1) * 0.35 })
				rings[i] = { ring = ring, seam = seam, R = R }
				local A = O + d * 2
				S.anim(0.8, function(a)
					local p = A:Lerp(P, a) + UP * (R / 2)
					local cf = CFrame.lookAt(p, p + d) * CFrame.Angles(-a * 10, 0, 0)
					ring.CFrame = cf
					seam.CFrame = cf
				end, function()
					if not (u.alive and ring.Parent) then
						return
					end
					-- salta e si posa piatta attorno al nemico
					local y = 0.7 + (i - 1) * 1.25
					local cf = CFrame.new(P + UP * y) * CFrame.Angles(0, 0, math.pi / 2)
					ring.CFrame = cf
					seam.CFrame = cf * CFrame.new(0.06, 0, 0)
					S.fx("thud", { pos = P, r = 2 })
					local _, list = S.hit(u, P, 3.5, 2 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = bag })
					if i == 3 then
						S.say(P + UP * 6, "TROPPO IMBOTTITO!", c1, 0.9)
						for j = 1, #list do
							S.status(list[j].u, "stun", 0.8)
						end
					end
				end)
			end, "giaccone ciambella")
		end
		G.after(1.6, function()
			if not u.alive then
				return
			end
			S.say(P + UP * 5, "PFFF...", WHITE, 0.6)
			S.warn(P, 5, 0.6, c)
			S.anim(0.55, function(a)
				for i = 1, 3 do
					local r = rings[i]
					if r and r.ring.Parent then
						local g = r.R * (1 + 0.35 * a) + math.sin(a * 30) * 0.15
						r.ring.Size = Vector3.new(1.3 * sz * (1 + 0.5 * a), g, g)
					end
				end
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "PUFF!", c = WHITE, size = 1.4 })
				S.show("confetti", P + UP * 3, { c = WHITE, n = 18 })
				S.fx("poof", { c = WHITE, pos = P + UP * 2, r = 5 })
				S.hit(u, P, 5, 9 * k, { knock = 36, up = 18, fx = item.fx, bag = bag })
				for i = 1, 3 do
					local r = rings[i]
					if r then
						r.ring:Destroy()
						r.seam:Destroy()
					end
				end
			end)
		end, "giaccone puff")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "giaccone")
		end,
	}
end
