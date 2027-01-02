-- DIVANO (stella C): un divano cade davanti a te, gli spuntano quattro zampette e trotterella
-- verso il nemico. Si ferma, alza il cuscino e fruga: "COSA C'E' QUI SOTTO?". E gli tira addosso
-- tutto quello che si era perso tra i cuscini, uno alla volta (cerchio d'avviso dove cade): una
-- macchinina, un calzino spaiato, un pezzo del puzzle... e per finire "IL BISCOTTO DI IERI!".
-- Lo fa due volte, poi si siede soddisfatto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)

	local function run(rec, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local H = 3 * sz
		local cCush = item.colors[1] or Color3.fromRGB(150, 40, 40)
		local c = G.fxColor(item.fx, cCush)
		local P = S.ground(G.pos(u) + dir * 6)
		local sofa = S.model(item, { height = H })
		rec.model = sofa
		S.warn(P, 3.5, 0.5, c)
		S.place(sofa, S.face(P + UP * 20, dir))
		local w, lid
		S.fly(sofa, P + UP * 20, P, 0.5, 0, function()
			if not sofa.Parent then
				return
			end
			S.fx("thud", { pos = P, r = 4 })
			S.place(sofa, S.face(P, dir))
			w = S.legs(sofa, { n = 4, len = 1.2 * sz, color = item.colors[3] or Color3.fromRGB(90, 60, 40), width = H * 0.45 })
			lid = S.lid(sofa, {
				size = Vector3.new(H * 1.1, 0.5 * sz, H * 0.45),
				pos = Vector3.new(0, H * 0.45, -H * 0.05),
				hinge = Vector3.new(0, 0, H * 0.22),
				color = cCush,
			})
			S.say(sofa, "CHI SI SIEDE?", cCush, 1)
		end)

		-- le cose perse sotto i cuscini: { testo, colore, misura, forma }
		local LOST = {
			{ "UNA MACCHININA!", Color3.fromRGB(220, 50, 50), Vector3.new(1.4, 0.8, 2.2), nil },
			{ "UN CALZINO SPAIATO!", Color3.fromRGB(90, 160, 230), Vector3.new(0.8, 2, 0.8), nil },
			{ "UN PEZZO DEL PUZZLE!", Color3.fromRGB(250, 200, 60), Vector3.new(1.8, 0.4, 1.8), nil },
			{ "UN BOTTONE!", Color3.fromRGB(240, 240, 240), Vector3.new(0.4, 1.6, 1.6), "Cylinder" },
			{ "UNA MATITA!", Color3.fromRGB(255, 150, 40), Vector3.new(0.5, 0.5, 2.6), nil },
			{ "IL BISCOTTO DI IERI!", Color3.fromRGB(210, 150, 80), Vector3.new(0.7, 3, 3), "Cylinder" },
		}
		local function rummage(t0, first)
			local steps = {
				-- trotterella verso il nemico
				{ t0, function()
					if not (S.alive(rec) and sofa.Parent and w and u.alive) then
						return
					end
					local e = S.enemy(u, 40)
					local here = S.cf(sofa).Position
					local to = e and G.pos(e) - G.flatDir(here, G.pos(e)) * 7 or here + dir * 6
					w:go(to, 22)
				end },
				-- si ferma, alza il cuscino e fruga
				{ t0 + 1.0, function()
					if not (S.alive(rec) and sofa.Parent and w) then
						return
					end
					w.token = nil
					w.moving = false
					if lid then
						lid:open(0.3, 75)
					end
					S.show("bubble", sofa, { tx = "COSA C'E' QUI SOTTO?", c = cCush })
					local base = S.cf(sofa)
					S.anim(1.2, function(a)
						if sofa.Parent then
							S.place(sofa, base * CFrame.Angles(0, 0, math.sin(a * 25) * 0.05))
						end
					end, function()
						if sofa.Parent then
							S.place(sofa, base)
						end
					end)
				end },
			}
			for n = 1, 3 do
				local it = LOST[(first and 0 or 3) + n]
				local last = (n == 3)
				steps[#steps + 1] = { t0 + 1.0 + n * 0.35, function()
					if not (S.alive(rec) and sofa.Parent and u.alive) then
						return
					end
					local e = S.enemy(u, 40)
					if not e then
						return
					end
					local T = S.ground(G.pos(e))
					local r = last and 3.6 or 2.6
					S.warn(T, r, 0.55, c)
					local thing = S.part({ size = it[3] * (last and 1.4 or 1), color = it[2], shape = it[4], life = 1.4 })
					local from = S.cf(sofa).Position + UP * (H * 0.8)
					S.fly(thing, from, T + UP * 0.6, 0.55, 5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", T + UP * 4, { tx = it[1], c = it[2], size = last and 1.1 or 0.8 })
						if last then
							S.show("props", T + UP, { c = it[2], n = 8, mode = "cube", size = 0.3 })
							S.hit(u, T, r, 6 * k, { fx = item.fx, knock = 22, up = 10, bag = rec })
						else
							S.hit(u, T, r, 3 * k, { fx = item.fx, knock = 6, bag = rec })
						end
						S.fade(thing, 0.5)
					end)
					S.spin(thing, 2, 0.55)
				end }
			end
			steps[#steps + 1] = { t0 + 2.6, function()
				if lid then
					lid:close(0.2)
				end
			end }
			S.seq(steps)
		end
		rummage(0.7, true)
		rummage(4.0, false)

		S.seq({
			{ 7.2, function()
				if sofa.Parent then
					S.say(sofa, "AAAH... RELAX.", cCush, 1)
					S.show("smoke", S.cf(sofa).Position, { c = cCush, n = 3 })
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 8
			rec.expires = G.now() + 8
			local u = S.owner(rec)
			dir = dir and Vector3.new(dir.X, 0, dir.Z) or S.dir(u)
			if dir.Magnitude < 0.01 then
				dir = S.dir(u)
			end
			run(rec, dir.Unit)
		end,
		onEnd = function(rec)
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.4)
			end
		end,
	}
end
