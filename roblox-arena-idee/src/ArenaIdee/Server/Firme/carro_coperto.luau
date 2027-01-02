-- CARRO COPERTO (stella J, build): il carro si piazza davanti a te e ti ripari dietro come sempre. Poi
-- soffia il vento della prateria, "FIUUU...": da sotto il carro rotolano fuori tre ROTOLACAMPO giganti,
-- palle di rami secchi che saltellano a ventaglio verso il nemico sulle loro tre corsie. Chi viene preso
-- ci resta "IMPIGLIATO!" (fermo un attimo), e in fondo i rotolacampo si sfasciano in un mucchio di rametti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TWIG = Color3.fromRGB(160, 125, 75)
	local DUST = Color3.fromRGB(215, 190, 140)
	local RANGE = 28

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local c = G.fxColor(item.fx, item.colors[1] or TWIG)
			local B = S.ground(G.pos(u) + S.dir(u) * 3)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = e and S.ground(G.pos(e)) or S.ground(B + S.dir(u) * 16)
				local d = G.flatDir(B, P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				local O = B + d * 3
				S.say(B + UP * 6, "FIUUU...", DUST, 0.8)
				S.show("smoke", O, { c = DUST, n = 5, r = 3 })
				local weeds = {}
				for i = -1, 1 do
					local a = i * math.rad(16)
					local v = Vector3.new(d.X * math.cos(a) - d.Z * math.sin(a), 0, d.X * math.sin(a) + d.Z * math.cos(a))
					S.part({ size = Vector3.new(2.4 * sz, 0.1, RANGE), cf = S.face(O + v * (RANGE / 2) + UP * 0.08, v), color = c, neon = true, transp = 0.55, life = 1.6 })
					local r = 1.6 * sz
					weeds[#weeds + 1] = { v = v, r = r, seen = {},
						outer = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2) * r, color = c, mat = "WoodPlanks", transp = 0.45, life = 2.8 }),
						inner = S.part({ size = Vector3.new(1.3, 1.3, 1.3) * r, color = TWIG, mat = "Wood", transp = 0.3, life = 2.8 }) }
				end
				local function put(w, p, roll)
					local cf = CFrame.new(p) * CFrame.fromAxisAngle(Vector3.new(-w.v.Z, 0, w.v.X), roll)
					w.outer.CFrame = cf
					w.inner.CFrame = cf * CFrame.Angles(0.6, 0.8, 0)
				end
				for i = 1, 3 do
					put(weeds[i], O + UP * weeds[i].r, 0)
				end
				S.warn(P, 3, 0.85, c)
				G.after(0.8, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					for i = 1, 3 do
						local w = weeds[i]
						local last = O + UP * 2
						S.anim(1, function(a)
							if not w.outer.Parent then
								return
							end
							local p = O + w.v * (RANGE * a)
							local hopY = math.abs(math.sin(a * math.pi * 4)) * 1.6
							put(w, p + UP * (w.r + hopY), a * RANGE / w.r)
							local hits = S.sweep(u, last, p + UP * 2, w.r + 0.6, 5 * k, { knock = 10, fx = item.fx, bag = rec }, w.seen)
							for j = 1, #hits do
								S.status(hits[j], "glue", 1.2, 1, u)
								S.show("label", G.pos(hits[j]) + UP * 5, { tx = "IMPIGLIATO!", c = TWIG, size = 0.9 })
							end
							last = p + UP * 2
						end, function()
							local p = w.outer.Position
							S.show("props", p, { mode = "cyl", c = TWIG, n = 6, size = 0.4 })
							S.fx("poof", { c = DUST, pos = p, r = 2 })
							S.remove(w.outer)
							S.remove(w.inner)
						end)
					end
				end, "carro rotolacampo")
			end, "carro coperto")
		end,
	}
end
