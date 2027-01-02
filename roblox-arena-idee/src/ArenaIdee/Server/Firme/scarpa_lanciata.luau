-- SCARPA LANCIATA (stella Q, throw): la scarpa che torna indietro come un boomerang resta. In piu' parte
-- la GARA DEL LANCIO DELLO STIVALE: uno stivale di gomma vola altissimo girando e atterra sul nemico, ma
-- di lato: "DI LATO!". Rimbalza e fa un'altra capriola: "A TESTA IN GIU'!". Al terzo salto atterra
-- dritto in piedi, "PERFETTO!", con i fuochi d'artificio. Prima di ogni atterraggio si accende il cerchio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(70, 160, 70)
	local YELLOW = Color3.fromRGB(255, 210, 50)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cA = item.colors[1] or GREEN
				local cB = item.colors[2] or YELLOW
				local c = G.fxColor(item.fx, cB)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local boot = S.prop("shoe", "boot", { cA, cB }, 2.6)
				S.remove(boot, 3.4)
				local yaw = S.face(Vector3.new(), d)
				local poses = { CFrame.Angles(0, 0, math.pi / 2), CFrame.Angles(math.pi, 0, 0), CFrame.new() }
				local texts = { "DI LATO!", "A TESTA IN GIU'!", "PERFETTO!" }
				local dmg = { 4, 4, 8 }
				local here = G.pos(u) + UP * 2
				S.say(u.model, "SI LANCIA!", cB, 0.6)
				local function hop(i, to, t, arc)
					S.warn(to, 3.5, t, c)
					S.fly(boot, here, to + UP * 1.3, t, arc, function()
						if not (boot.Parent and S.alive(rec) and u.alive) then
							return
						end
						S.place(boot, CFrame.new(to + UP * 1.3) * yaw * poses[i])
						here = to + UP * 1.3
						S.show("label", to + UP * 5, { tx = texts[i], c = (i == 3) and cB or cA, size = (i == 3) and 1.3 or 0.9 })
						S.fx("thud", { pos = to, r = 3 })
						if i == 3 then
							S.show("firework", to + UP * 6, { c = cB, c2 = cA, n = 3 })
							S.show("confetti", to + UP * 3, { c = cA, c2 = cB, n = 16, r = 3 })
							S.hit(u, to, 3.5, dmg[i] * k, { knock = 14, up = 10, fx = item.fx, bag = rec })
						else
							S.hit(u, to, 3.5, dmg[i] * k, { knock = 4, up = 8, bag = rec })
						end
					end, i + 1)
				end
				hop(1, P, 0.9, 14)
				local function again(i, t, arc)
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e2 = S.enemy(u, 55)
					local Q = S.ground(e2 and G.pos(e2) or (here + d * 4))
					if (Q - here).Magnitude > 16 then
						Q = S.ground(here + G.flatDir(here, Q) * 16)
					end
					hop(i, Q, t, arc)
				end
				G.after(0.95, function()
					again(2, 0.6, 6)
				end, "scarpa_lanciata 2")
				G.after(1.6, function()
					again(3, 0.7, 8)
				end, "scarpa_lanciata 3")
				G.after(3, function()
					if boot.Parent then
						S.fade(boot, 0.3)
					end
				end, "scarpa_lanciata via")
			end, "scarpa_lanciata gara")
		end,
	}
end
