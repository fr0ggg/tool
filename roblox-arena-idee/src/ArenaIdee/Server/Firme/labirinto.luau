-- LABIRINTO (stella E): attorno al nemico mirato si disegna a terra una SPIRALE di linee verdi (l'avviso).
-- Poi le linee crescono di colpo in siepi ("SPUNTANO!"): il nemico si ritrova al centro di un corridoio
-- a chiocciola, confuso ("DOV'E' L'USCITA?!"), mentre tu lo vedi dall'alto con una colonna di luce
-- sopra di lui. Se dopo un po' e' ancora dentro, le siepi tirano fuori le spine e si stringono:
-- "SPINE!". Poi le siepi rientrano nel terreno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HEDGE = Color3.fromRGB(50, 120, 50)
	local LEAF = Color3.fromRGB(110, 190, 80)
	local THORN = Color3.fromRGB(200, 60, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 6
			rec.expires = G.now() + 6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c1 = item.colors[1] or HEDGE
			local c2 = G.fxColor(item.fx, item.colors[2] or LEAF)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local H = 5 * sz
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				local at = S.ground(e and G.pos(e) or S.aim(u, rec.ps.aim, 40))
				-- spirale: r = 3 .. 9.5, un giro e mezzo, l'uscita verso l'esterno
				local segs = {}
				local n = 14
				local turns = math.pi * 3
				local function spiral(i)
					local th = turns * i / n
					local r = (3 + 6.5 * i / n) * sz
					return at + Vector3.new(math.cos(th) * r, 0, math.sin(th) * r)
				end
				for i = 1, n do
					local a, b = spiral(i - 1), spiral(i)
					local len = (b - a).Magnitude + 0.6
					local p = S.part({ size = Vector3.new(0.4, 0.12, len), cf = CFrame.lookAt(a:Lerp(b, 0.5) + UP * 0.07, b + UP * 0.07), color = c2, neon = true, life = 5.5 })
					segs[i] = { p = p, mid = a:Lerp(b, 0.5), b = b, len = len }
				end
				S.warn(at, 9.5 * sz, 0.8, c2)
				S.say(at + UP * 3, "...?", c2, 0.8)
				G.after(0.8, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					-- le siepi crescono
					for i = 1, n do
						segs[i].p.Material = Enum.Material.Grass
						segs[i].p.Color = c1
						segs[i].p.CanCollide = true
					end
					S.anim(0.3, function(a)
						local h = 0.12 + (H - 0.12) * S.ease.back(a)
						for i = 1, n do
							local s = segs[i]
							s.p.Size = Vector3.new(1.4, h, s.len)
							s.p.CFrame = CFrame.lookAt(s.mid + UP * h / 2, s.b + UP * h / 2)
						end
					end)
					S.show("label", at + UP * (H + 2), { tx = "SPUNTANO!", c = c2, size = 1.3 })
					S.fx("uproot", { pos = at, r = 9 * sz })
					local _, list = S.hit(u, at, 9.5 * sz, 5 * k, { knock = 0, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "confuse", 2.5, 1, u)
						S.show("bubble", list[i].u, { tx = "DOV'E' L'USCITA?!", c = Color3.new(1, 1, 1) })
					end
					-- tu lo vedi dall'alto
					S.show("spot", at, { c = c2, r = 3, dur = 2.5 })
					S.title(u, "VISTA DALL'ALTO", c2)
				end, "labirinto cresce")
				-- se e' ancora dentro: spine e siepi che si stringono
				G.after(2.4, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.warn(at, 6 * sz, 0.8, THORN)
					S.say(at + UP * (H + 1), "CRRR...", THORN, 0.8)
					for i = 1, n do
						if segs[i].p.Parent then
							segs[i].p.Color = c1:Lerp(THORN, 0.35)
						end
					end
				end, "labirinto spine")
				G.after(3.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", at + UP * (H + 2), { tx = "SPINE!", c = THORN, size = 1.4 })
					S.show("props", at + UP * 2, { c = c1, c2 = LEAF, n = 10, mode = "wedge" })
					S.hit(u, at, 6 * sz, 10 * k, { knock = 50, up = 20, stun = 0.5, fx = item.fx, bag = rec })
					-- le siepi si stringono un po' e poi rientrano nel terreno
					S.anim(1.2, function(a)
						for i = 1, n do
							local s = segs[i]
							if s.p.Parent then
								local h = H * (1 - S.ease.inOut(a))
								local m = at:Lerp(s.mid, 1 - 0.25 * math.min(1, a * 3))
								s.p.Size = Vector3.new(1.4, math.max(0.1, h), s.len)
								s.p.CFrame = CFrame.lookAt(m + UP * h / 2, m + (s.b - s.mid) + UP * h / 2)
							end
						end
					end, function()
						for i = 1, n do
							S.remove(segs[i].p)
						end
					end)
				end, "labirinto chiude")
			end, "labirinto")
		end,
	}
end
