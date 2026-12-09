-- TUTA DA APICOLTORE (stella N, buff): la tuta bianca ti fa resistere a tutto e ti cura come sempre, e in
-- testa ti spunta il cappello col velo. In piu' tre api curiose arrivano da tutte le parti per pungerti...
-- "TOINK!": il pungiglione si piega sulla tuta e ogni ape rimbalza via come una palla da biliardo, dritta
-- sul nemico (ogni volta un cerchio d'avviso dove arriva), girando su se stessa tutta stordita: "BZOING!".
-- All'ultima sponda: "CARAMBOLA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUIT = Color3.fromRGB(245, 245, 240)
	local NET = Color3.fromRGB(60, 60, 70)
	local BEE = Color3.fromRGB(255, 205, 40)
	local BLACK = Color3.fromRGB(30, 30, 30)

	local function makeBee(L)
		local b = {
			body = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.8, 1.2), color = BEE, life = L }),
			band = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.85, 0.85), color = BLACK, life = L }),
			wl = S.part({ size = Vector3.new(0.8, 0.06, 0.5), color = Color3.fromRGB(220, 240, 255), transp = 0.3, life = L }),
			wr = S.part({ size = Vector3.new(0.8, 0.06, 0.5), color = Color3.fromRGB(220, 240, 255), transp = 0.3, life = L }),
		}
		return b
	end

	local function placeBee(b, pos, look, t, spin)
		if not b.body.Parent then
			return
		end
		if look.Magnitude < 0.05 then
			look = Vector3.new(0, 0, -1)
		end
		local cf = CFrame.lookAt(pos, pos + look) * CFrame.Angles(0, 0, spin)
		b.body.CFrame = cf
		b.band.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
		local f = math.sin(t * 40) * 0.7
		b.wl.CFrame = cf * CFrame.new(0.6, 0.4, 0) * CFrame.Angles(0, 0, f)
		b.wr.CFrame = cf * CFrame.new(-0.6, 0.4, 0) * CFrame.Angles(0, 0, -f)
	end

	local function suit(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SUIT
		local c = G.fxColor(item.fx, BEE)
		local L = 3.4
		local brim = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 3, 3), color = cS, life = L })
		local veil = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 2.2, 2.2), color = NET, transp = 0.55, life = L })
		local bees = {}
		for i = 1, 3 do
			bees[i] = { b = makeBee(L), pos = G.pos(u) + Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * 14 + UP * 6, look = UP * -1, spin = 0 }
		end
		S.loop(function(dt, t)
			if not brim.Parent then
				return false
			end
			if u.alive and u.root then
				local h = G.pos(u)
				brim.CFrame = CFrame.new(h + UP * 3.3) * CFrame.Angles(0, 0, math.pi / 2)
				veil.CFrame = CFrame.new(h + UP * 2.5) * CFrame.Angles(0, 0, math.pi / 2)
			end
			for i = 1, 3 do
				placeBee(bees[i].b, bees[i].pos, bees[i].look, t + i, bees[i].spin)
			end
			return true
		end, L)
		S.say(u.model, "NIENTE MI PUNGE!", cS, 0.8)
		for i = 1, 3 do
			local B = bees[i]
			G.after(0.2 + (i - 1) * 0.45, function()
				if not u.alive then
					return
				end
				local p0 = B.pos
				S.say(B.b.body, "BZZ!", BEE, 0.4)
				S.anim(0.4, function(a)
					local tgt = G.pos(u) + UP * 1.5
					B.look = tgt - B.pos
					B.pos = p0:Lerp(tgt, a * a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", G.pos(u) + UP * 5, { tx = "TOINK!", c = cS, size = 1 })
					local e = S.enemy(u, 60)
					local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 15))
					S.warn(P, 3.5, 0.6, c)
					local q0 = B.pos
					B.look = Vector3.new(P.X - q0.X, 0, P.Z - q0.Z)
					S.anim(0.6, function(a)
						B.pos = q0:Lerp(P + UP * 2, a) + UP * math.sin(a * math.pi) * 3
						B.spin = a * 14
					end, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 6, { tx = i == 3 and "CARAMBOLA!" or "BZOING!", c = BEE, size = i == 3 and 1.4 or 1.1 })
						S.fx("pop", { c = BEE, pos = P + UP * 2, r = 3 })
						local _, list = S.hit(u, P, 3.5, (i == 3 and 8 or 5) * k, { knock = i == 3 and 22 or 8, up = i == 3 and 10 or 0, fx = item.fx, bag = bag })
						if i == 3 then
							for n = 1, #list do
								S.status(list[n].u, "confuse", 1.2)
							end
						end
						local q1 = B.pos
						S.anim(0.4, function(a)
							B.pos = q1 + UP * 8 * a
						end)
						for _, p in pairs(B.b) do
							S.fade(p, 0.4)
						end
					end)
				end)
			end, "tuta da apicoltore")
		end
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				suit(ps, item)
			end, "tuta da apicoltore")
		end,
	}
end
