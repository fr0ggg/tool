-- SPARAPALLINE (stella I, shoot): le cinque palline di fila restano. Al primo colpo e poi ogni quarto,
-- attorno al nemico si gonfia una PISCINETTA DI PLASTICA ("FFFF... PISCINA!") e il cannoncino la riempie
-- con una cascata di palline colorate, pom pom pom: chi ci sta dentro affonda e cammina piano. Poi il
-- cerchio lampeggia e "BOING!": tutte le palline saltano fuori insieme e lo sparano in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 215, 50)
	local BLUE = Color3.fromRGB(60, 130, 240)
	local NB = 12
	local NR = 8

	local function pit(ps, item)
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
		local yellow = item.colors[1] or YELLOW
		local blue = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, yellow)
		local P = S.ground(G.pos(e))
		local R = 5
		local L = 3.6
		local ring = {}
		for i = 1, NR do
			local a = (i - 1) * math.pi * 2 / NR
			local p = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R
			ring[i] = S.part({ shape = "Cylinder", size = Vector3.new(4.1, 1.4, 1.4), color = (i % 2 == 0) and blue or Color3.new(1, 1, 1), life = L,
				cf = CFrame.lookAt(p, p + Vector3.new(-math.sin(a), 0, math.cos(a))) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.new(0, 0.7, 0) })
			ring[i].Size = Vector3.new(4.1, 0.2, 0.2)
		end
		S.say(P + UP * 5, "FFFF... PISCINA!", blue, 0.9)
		S.warn(P, R, 1.2, c)
		S.anim(0.4, function(a)
			for i = 1, NR do
				if ring[i].Parent then
					local w = 0.2 + 1.2 * S.ease.back(a)
					ring[i].Size = Vector3.new(4.1, w, w)
				end
			end
		end)
		-- la cascata di palline dal cannoncino
		local balls, rest = {}, {}
		local palette = { yellow, blue, Color3.fromRGB(255, 80, 90), Color3.fromRGB(90, 220, 110), Color3.fromRGB(200, 100, 255) }
		for i = 1, NB do
			local a = math.random() * math.pi * 2
			local r = math.random() * (R - 1.3)
			rest[i] = P + Vector3.new(math.cos(a) * r, 0.6 + math.floor((i - 1) / 6) * 0.9, math.sin(a) * r)
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = palette[(i - 1) % 5 + 1], life = L })
			balls[i].CFrame = CFrame.new(G.pos(u) + UP * 2)
			balls[i].Transparency = 1
			S.seq({
				{ 0.35 + i * 0.07, function()
					if not (u.alive and balls[i].Parent) then
						return
					end
					balls[i].Transparency = 0
					S.fly(balls[i], G.pos(u) + UP * 2, rest[i], 0.45, 7)
				end },
			})
		end
		S.seq({
			{ 0.9, function()
				if u.alive then
					S.show("label", P + UP * 5, { tx = "POM POM POM!", c = yellow, size = 0.9 })
				end
			end },
			{ 1.35, function()
				if not u.alive then
					return
				end
				S.hit(u, P, R, 2 * k, { knock = 0, slow = 1.6, fx = item.fx, bag = bag })
				S.warn(P, R, 0.8, blue)
			end },
			{ 2.2, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "BOING!", c = blue, size = 1.4 })
				S.show("confetti", P + UP * 2, { c = yellow, c2 = blue, n = 14 })
				S.fx("pulse", { c = c, pos = P, r = R })
				S.hit(u, P, R, 8 * k, { knock = 6, up = 32, fx = item.fx, bag = bag })
				for i = 1, NB do
					local b = balls[i]
					if b.Parent then
						local out = G.flatDir(P, rest[i])
						if out.Magnitude < 0.1 then
							out = Vector3.new(1, 0, 0)
						end
						S.fly(b, rest[i], S.ground(P + out * (R + 4 + math.random() * 4)) + UP * 0.5, 0.7, 9, function()
							S.fade(b, 0.3)
						end)
					end
				end
				for i = 1, NR do
					S.fade(ring[i], 0.5)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.pitT or -10) < 3.5 then
				return
			end
			w.pitT = G.now()
			pit(ps, item)
		end,
	}
end
