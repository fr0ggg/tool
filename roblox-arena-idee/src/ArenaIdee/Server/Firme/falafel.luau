-- FALAFEL (stella G, sparo): le polpette normali restano. Al primo colpo e poi ogni 5 lanci una pita
-- tonda che rotola come una ruota fino al nemico (a terra il cerchio: l'avviso). "AVVOLGO!": la sfoglia
-- gli si arrotola attorno e lo tiene stretto, tre falafel ci piombano dentro dall'alto "TUM! TUM! TUM!"
-- facendo tremare il terreno, e alla fine la salsa bianca schizza fuori da sopra: "STRIZZ!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BREAD = Color3.fromRGB(230, 195, 140)
	local SAUCE = Color3.fromRGB(250, 248, 235)

	local function wrap(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local R = 4 * sz
		local ball = item.colors[1] or Color3.fromRGB(140, 90, 50)
		local c = G.fxColor(item.fx, ball)
		local e = S.enemy(u, 45)
		local at = S.ground(e and G.pos(e) or S.aim(u, ps.aim, 35))
		local d = G.flatDir(G.pos(u), at)
		local from = S.ground(G.pos(u) + d * 2)
		S.warn(at, R, 0.9, c)
		S.say(u.model, "UNA PITA!", BREAD, 0.7)
		-- la pita rotola come una ruota (asse di lato)
		local pita = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 4.6, 4.6) * sz, color = BREAD, mat = "Sand", life = 3 })
		S.anim(0.65, function(a)
			local p = from:Lerp(at, a) + UP * 2.3 * sz
			pita.CFrame = S.face(p, d) * CFrame.Angles(-a * 9, 0, 0)
		end)
		local roll
		G.after(0.9, function()
			if not (u.alive and pita.Parent) then
				return
			end
			-- si arrotola attorno: diventa un tubo in piedi
			S.remove(pita)
			S.show("label", at + UP * 6, { tx = "AVVOLGO!", c = BREAD, size = 1.1 })
			roll = S.part({ shape = "Cylinder", size = Vector3.new(5, R * 1.2, R * 1.2), cf = CFrame.new(at + UP * 2.5) * CFrame.Angles(0, 0, math.pi / 2), color = BREAD, mat = "Sand", transp = 0.25, life = 2.2 })
			local _, list = S.hit(u, at, R, 4 * k, { knock = 0, fx = item.fx, bag = w })
			for i = 1, #list do
				S.status(list[i].u, "glue", 1.4, 1, u)
			end
			for i = 1, 3 do
				G.after(0.2 + (i - 1) * 0.25, function()
					if not (u.alive and roll.Parent) then
						return
					end
					local f = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3) * sz, color = ball, mat = "Sand", life = 0.6 })
					local x = Vector3.new((i - 2) * 0.6, 0, 0)
					S.fly(f, at + x + UP * 12, at + x + UP * 3, 0.22, 0, function()
						S.remove(f)
						if not u.alive then
							return
						end
						S.show("label", at + UP * (5 + i), { tx = "TUM!", c = c, size = 0.8 })
						S.fx("thud", { pos = at, r = R })
						S.hit(u, at, R, 3 * k, { knock = 0, fx = item.fx, bag = w })
					end)
				end, "falafel")
			end
		end, "falafel")
		G.after(2, function()
			if not (u.alive and roll and roll.Parent) then
				return
			end
			-- STRIZZ: il rotolo si stringe e la salsa schizza fuori
			S.anim(0.2, function(a)
				if roll.Parent then
					roll.Size = Vector3.new(5 + a * 2, R * 1.2 * (1 - a * 0.4), R * 1.2 * (1 - a * 0.4))
				end
			end, function()
				if not u.alive then
					return
				end
				S.show("label", at + UP * 7, { tx = "STRIZZ!", c = SAUCE, size = 1.2 })
				S.show("props", at + UP * 4, { c = SAUCE, n = 8, mode = "ball" })
				S.hit(u, at, R, 5 * k, { knock = 35, up = 12, fx = item.fx, bag = w })
				S.fade(roll, 0.4)
			end)
		end, "falafel")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if w and (w.n or 1) % 5 == 1 then
				wrap(ps, item, w)
			end
		end,
	}
end
