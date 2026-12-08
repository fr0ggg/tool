-- LANCIA (stella C, arma): gli affondi normali restano. Al primo colpo e poi ogni 4 la LANCI: dove cadra'
-- si accende un cerchio, la lancia vola ad arco e si pianta per terra con un'onda d'urto ("TUNNN!") e
-- resta li' a vibrare. Poi fischi "FIIIU!": la lancia si stacca da terra, gira in aria come un'elica
-- (cerchio sotto: chi ci resta viene affettato) e torna dritta nella tua mano, infilzando chi trova sulla
-- riga del ritorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 105, 60)
	local STEEL = Color3.fromRGB(200, 205, 215)

	local function makeSpear()
		local shaft = S.part({ shape = "Cylinder", size = Vector3.new(6, 0.35, 0.35), color = WOOD, life = 4.5 })
		local tip = S.part({ size = Vector3.new(0.5, 0.5, 1.2), color = STEEL, mat = "Metal", life = 4.5 })
		return shaft, tip
	end

	-- mette la lancia con la punta in "pos" e il manico verso "back"
	local function poseSpear(shaft, tip, pos, look)
		shaft.CFrame = CFrame.lookAt(pos - look * 3.2, pos) * CFrame.Angles(0, math.pi / 2, 0)
		tip.CFrame = CFrame.lookAt(pos, pos + look)
	end

	local function throwSpear(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, STEEL)
		local aim = S.aim(u, ps.aim, 30)
		local t = G.nearestEnemy(u.team, aim, 10)
		local land = S.ground(t and G.pos(t) or aim)
		local r = 6 * math.max(1, math.sqrt(item.size or 1))
		local from = u.root.Position + UP * 2
		local shaft, tip = makeSpear()
		S.say(u.model, "HOP!", WOOD, 0.5)
		S.warn(land, r, 0.6, c)
		local prev = from
		S.anim(0.6, function(a)
			if shaft.Parent then
				local p = from:Lerp(land, a) + UP * (8 * 4 * a * (1 - a))
				local look = (p - prev).Magnitude > 0.01 and (p - prev).Unit or UP
				poseSpear(shaft, tip, p, look)
				prev = p
			end
		end, function()
			if not u.alive then
				S.remove(shaft)
				S.remove(tip)
				return
			end
			poseSpear(shaft, tip, land + UP * 0.6, -UP)
			S.fx("crater", { pos = land, r = 2.5 })
			S.show("ring", land, { c = c, r = r, n = 2 })
			S.show("label", land + UP * 5, { tx = "TUNNN!", c = c })
			S.hit(u, land + UP * 1.5, r, 10 * k, { knock = 45, fx = item.fx, bag = w })
			S.anim(0.7, function(a)
				if shaft.Parent then
					local wob = math.sin(a * 40) * (1 - a) * 0.25
					poseSpear(shaft, tip, land + UP * 0.6, (-UP + Vector3.new(wob, 0, wob)).Unit)
				end
			end)
			-- il fischio: elica sul posto (avviso 0,6 s), poi ritorno sulla riga
			S.seq({
				{ 0.8, function()
					if not (u.alive and shaft.Parent) then
						return
					end
					S.say(u.model, "FIIIU!", Color3.new(1, 1, 1), 0.7)
					S.warn(land, 4, 0.6, c)
					local home = G.pos(u)
					for i = 1, 3 do
						S.warn(S.ground(land:Lerp(home, i / 4)), 1.8, 1, c)
					end
					S.anim(0.8, function(a)
						if shaft.Parent then
							local ang = a * math.pi * 8
							local look = Vector3.new(math.cos(ang), 0, math.sin(ang))
							poseSpear(shaft, tip, land + UP * 2.5 + look * 3, look)
						end
					end, function()
						if not u.alive then
							S.remove(shaft)
							S.remove(tip)
							return
						end
						S.hit(u, land + UP * 1.5, 4, 5 * k, { knock = 20, bag = w })
						S.fx("swing", { model = u.model, c = c })
						local seen = {}
						local start = land + UP * 2.5
						local last = start
						S.anim(0.35, function(a)
							if not (u.alive and shaft.Parent) then
								return
							end
							local goal = u.root.Position + UP * 1.5
							local p = start:Lerp(goal, a)
							poseSpear(shaft, tip, p, (goal - start).Magnitude > 0.1 and (goal - start).Unit or UP)
							S.sweep(u, last, p, 1.6, 6 * k, { knock = 30, fx = item.fx, bag = w }, seen)
							last = p
						end, function()
							S.remove(shaft)
							S.remove(tip)
							if u.alive and u.model then
								S.say(u.model, "PRESA!", WOOD, 0.5)
							end
						end)
					end)
				end },
			})
		end)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return throwSpear(ps, item, w)
		end,
	}
end
