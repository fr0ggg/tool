-- FISCHIETTO (stella E): un fischietto d'argento ti salta in bocca e soffi a lungo "TRIIIIII!"
-- (onde sonore che escono a cerchi). Intanto, attorno al nemico mirato, un cerchio di gesso bianco si
-- disegna a pezzi, come una lancetta che fa il giro. Quando il fischio finisce e il cerchio e' chiuso,
-- chi e' rimasto dentro si blocca come una STATUA grigia per un secondo ("FERMO!"). Poi un fischietto
-- corto, "PRRT!", e la statua si sblocca con uno scossone.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local CHALK = Color3.fromRGB(250, 250, 250)
	local STONE = Color3.fromRGB(150, 150, 155)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = item.colors[1] or SILVER
			local red = item.colors[2] or Color3.fromRGB(220, 40, 40)
			local R = 5 * math.clamp(item.size or 1, 0.8, 1.6)
			-- il fischietto davanti alla bocca, con il cordino rosso
			local wh = S.part({ size = Vector3.new(0.5, 0.5, 1) , color = c, mat = "Metal", life = 2.2 })
			local cord = S.part({ size = Vector3.new(0.1, 1.2, 0.1), color = red, life = 2.2 })
			S.anim(1.5, function(a)
				if wh.Parent and u.root then
					local cf = u.root.CFrame * CFrame.new(math.sin(a * 60) * 0.05, 1.4, -1)
					wh.CFrame = cf
					cord.CFrame = cf * CFrame.new(0, -0.6, 0.3)
				end
			end, function()
				S.fade(wh, 0.4)
				S.fade(cord, 0.4)
			end)
			S.say(u.model, "TRIIIIII!", CHALK, 1.4)
			for i = 0, 2 do
				G.after(i * 0.45, function()
					if u.alive then
						S.show("ring", G.pos(u) + UP * 1.4, { c = CHALK, r = 6 + i * 2, n = 1 })
					end
				end, "fischio onda")
			end
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				local at = S.ground(e and G.pos(e) or S.aim(u, rec.ps.aim, 40))
				-- il cerchio di gesso si disegna a pezzi in 1,2 s (anche questo e' l'avviso)
				local n = 12
				local segs = {}
				local chord = 2 * R * math.sin(math.pi / n) + 0.2
				S.warn(at, R, 1.25, CHALK)
				S.anim(1.2, function(a)
					local want = math.floor(a * n + 0.001)
					while #segs < want do
						local i = #segs + 1
						local ang = (i - 0.5) * math.pi * 2 / n
						local p = at + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R + UP * 0.08
						local tang = Vector3.new(-math.sin(ang), 0, math.cos(ang))
						segs[i] = S.part({ size = Vector3.new(0.35, 0.1, chord), cf = CFrame.lookAt(p, p + tang), color = CHALK, neon = true, life = 2.6 })
					end
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					-- fine del fischio: chi e' dentro diventa una statua
					S.show("label", at + UP * 6, { tx = "FERMO!", c = CHALK, size = 1.4 })
					S.flash(at + UP * 2, CHALK, R)
					local _, list = S.hit(u, at, R, 7 * k, { knock = 0, freeze = 1, fx = item.fx, bag = rec })
					local statues = {}
					for i = 1, #list do
						local o = list[i].u
						local p = G.pos(o)
						statues[i] = { o = o, p = S.part({ size = Vector3.new(2.4, 5, 2.4), cf = CFrame.new(p), color = STONE, mat = "Slate", transp = 0.35, life = 1.4 }) }
						S.show("glyphs", o, { tx = "!", c = STONE, n = 3, mode = "burst", dur = 0.8 })
					end
					G.after(1, function()
						S.say(u.model, "PRRT!", CHALK, 0.6)
						for i = 1, #statues do
							local st = statues[i]
							if st.p.Parent then
								S.fx("poof", { c = STONE, pos = st.p.Position, r = 3 })
								S.remove(st.p)
							end
							if st.o.alive and S.alive(rec) and u.alive then
								S.hitOne(u, st.o, 3 * k, { knock = 25, fx = item.fx, bag = rec })
							end
						end
						for i = 1, #segs do
							if segs[i].Parent then
								S.fade(segs[i], 0.4)
							end
						end
					end, "fischio fine")
				end)
			end, "fischietto")
		end,
	}
end
