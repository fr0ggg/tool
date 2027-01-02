-- SILENZIO (stella F, colpo): "SHHH!". Una grande campana di vetro scende piano dal cielo sul nemico
-- (cerchio blu a terra). Quando si posa, dentro cala il silenzio: compare solo un "...", lui sbadiglia e
-- si addormenta con le Z che girano. Poi qualcuno bussa sul vetro, "TOC TOC!", la campana trema e va in
-- mille pezzi: "CRASH!", e chi dormiva salta per aria spaventato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NIGHT = Color3.fromRGB(40, 50, 110)
	local GLASS = Color3.fromRGB(190, 220, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or NIGHT)
			local R = 3.5 * math.clamp(item.size or 1, 0.8, 1.5)
			S.say(u.model, "SHHH!", GLASS, 0.9)
			S.show("glyphs", u, { tx = "~", c = GLASS, n = 3, mode = "rise", dur = 0.8 })
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				local at = S.ground(e and G.pos(e) or S.aim(u, rec.ps.aim, 40))
				local H = 7
				-- la campana: cilindro di vetro, bordo scuro e pomello in cima
				local bell = S.part({ shape = "Cylinder", size = Vector3.new(H, R * 2, R * 2), color = GLASS, mat = "Glass", transp = 0.55, life = 3.2 })
				local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.3, R * 2 + 0.4, R * 2 + 0.4), color = c, life = 3.2 })
				local knob = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = GLASS, mat = "Glass", transp = 0.3, life = 3.2 })
				local up = CFrame.Angles(0, 0, math.pi / 2)
				local function put(y, jx)
					local p = at + UP * (y + H / 2) + Vector3.new(jx or 0, 0, 0)
					bell.CFrame = CFrame.new(p) * up
					rim.CFrame = CFrame.new(p - UP * (H / 2 - 0.15)) * up
					knob.CFrame = CFrame.new(p + UP * (H / 2 + 0.5))
				end
				put(14)
				S.warn(at, R, 0.9, c)
				S.anim(0.9, function(a)
					put(14 * (1 - S.ease.inOut(a)))
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.fx("thud", { pos = at, r = R })
					S.say(at + UP * 4, "...", GLASS, 1.4)
					local _, list = S.hit(u, at, R, 4 * k, { knock = 0, fx = item.fx, bag = rec })
					for i = 1, math.min(#list, 3) do
						local o = list[i].u
						S.status(o, "sleep", 1.4, 1, u)
						S.show("glyphs", o, { tx = "Z", c = GLASS, n = 4, mode = "orbit", dur = 1.4 })
						S.show("tint", o, { c = c, dur = 1.2 })
					end
				end)
				-- bussano sul vetro: la campana trema (avviso), poi CRASH
				S.seq({
					{ 1.6, function()
						if not bell.Parent then
							return
						end
						S.say(knob, "TOC TOC!", GLASS, 0.7)
						S.warn(at, R + 1, 0.6, GLASS)
						S.anim(0.6, function(a)
							put(0, math.sin(a * 40) * 0.15 * a)
						end)
					end },
					{ 2.2, function()
						S.remove(bell)
						S.remove(rim)
						S.remove(knob)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("props", at + UP * 3, { mode = "wedge", c = GLASS, n = 12 })
						S.flash(at + UP * 3, GLASS, R + 1)
						S.show("label", at + UP * 5, { tx = "CRASH!", c = GLASS, size = 1.3 })
						S.hit(u, at, R + 1, 9 * k, { knock = 25, up = 14, fx = item.fx, bag = rec })
					end },
				})
			end, "silenzio")
		end,
	}
end
