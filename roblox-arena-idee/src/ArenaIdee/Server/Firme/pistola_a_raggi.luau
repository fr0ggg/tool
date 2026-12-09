-- PISTOLA LASER (stella E, arma): i colpi normali restano. Al primo colpo e poi ogni 5 l'antenna sulla
-- pistola si accende e cresce mentre fa "VUUUuu..." e la traiettoria si illumina per terra (l'avviso).
-- Poi partono tre anelli verdi uno dopo l'altro che si allargano in volo: chi ne attraversa uno
-- rimbalza via molle come una gelatina ("BOING! BOING!") e si rimpicciolisce un po'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(90, 255, 110)

	local function rings(ps, item, w)
		local u = ps.unit
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[3] or GREEN)
		local from = G.pos(u) + UP * 1.5
		local aimP = (ps.aim and typeof(ps.aim.pos) == "Vector3") and ps.aim.pos or (from + S.dir(u) * 24)
		local d = G.flatDir(from, aimP)
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = math.clamp(Vector3.new(aimP.X - from.X, 0, aimP.Z - from.Z).Magnitude + 6, 16, 34)
		local to = from + d * L
		-- l'antenna che si carica sopra la mano
		local bulb = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = c, neon = true, life = 0.7 })
		S.anim(0.6, function(a)
			if bulb.Parent and u.alive and u.root then
				local s = 0.3 + a * 0.6 + math.sin(a * 40) * 0.08
				bulb.Size = Vector3.new(s, s, s)
				bulb.CFrame = u.root.CFrame * CFrame.new(1.2, 1.6 + a * 0.6, -1.2)
			end
		end, function()
			S.remove(bulb)
		end)
		S.say(u.model, "VUUUuu...", c, 0.6)
		S.fx("line", { from = S.ground(from) + UP * 0.2, to = S.ground(to) + UP * 0.2, c = c, w = 4 })
		S.warn(S.ground(to), 4, 0.6, c)
		for n = 0, 2 do
			G.after(0.6 + n * 0.18, function()
				if not (u.alive and ps.weapon == w) then
					return
				end
				local dots = {}
				for i = 1, 6 do
					dots[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = c, neon = true, life = 0.8 })
				end
				local seen = {}
				local last = from
				S.anim(0.55, function(a)
					local p = from:Lerp(to, a)
					local rr = 1 + a * 3
					for i = 1, 6 do
						local ang = i / 6 * math.pi * 2 + a * 4
						if dots[i].Parent then
							dots[i].CFrame = CFrame.new(p + (side * math.cos(ang) + UP * math.sin(ang)) * rr)
						end
					end
					local hits = S.sweep(u, last, p, rr, 4 * k, { knock = 5, fx = item.fx, bag = w }, seen)
					for j = 1, #hits do
						local o = hits[j]
						-- rimbalzo molle: su, giu', e di nuovo su
						G.knock(o, d * 40 + UP * 70)
						S.show("label", G.pos(o) + UP * 3, { tx = "BOING!", c = c })
						S.show("tint", o, { c = c, dur = 0.8 })
						G.after(0.45, function()
							if o.alive then
								G.knock(o, d * 15 + UP * 40)
								S.show("label", G.pos(o) + UP * 3, { tx = "BOING!", c = c, size = 0.6 })
							end
						end, "gelatina")
					end
					last = p
				end, function()
					for i = 1, 6 do
						S.fade(dots[i], 0.2)
					end
				end)
			end, "anello")
		end
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not (w and ps.unit and ps.unit.alive) then
				return false
			end
			if (w.n or 1) % 5 ~= 1 then
				return false
			end
			rings(ps, item, w)
			item.ready = G.now() + 1.1
			return true
		end,
	}
end
