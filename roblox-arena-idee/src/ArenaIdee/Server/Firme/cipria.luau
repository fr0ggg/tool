-- CIPRIA (stella Q, aura): la nuvola di cipria normale resta. In piu' sotto il nemico si apre una CIALDA
-- DI CIPRIA gigante, rosa con il bordo dorato (e' l'avviso), e un PIUMINO grande come un pallone ci rimbalza
-- sopra girandogli attorno: "POF! POF! POF!", ogni salto alza uno sbuffo rosa piu' grosso. Poi il piumino
-- sale sopra di lui e si gonfia di tutta la cipria della cialda fino a diventare un PIUMONE: "UN ULTIMO
-- TOCCO...". Gli si siede addosso, "PUFFF!", schiacciandolo, e quando si rialza lui e' tutto bianco e gira
-- su se stesso confuso: "TUTTO INCIPRIATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local POWDER = Color3.fromRGB(255, 205, 210)
	local PUFF = Color3.fromRGB(255, 245, 248)
	local GOLD = Color3.fromRGB(225, 180, 80)
	local RIBBON = Color3.fromRGB(240, 120, 160)

	local function powder(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not (e and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or POWDER
		local c = G.fxColor(item.fx, RIBBON)
		local P = S.ground(G.pos(e))
		local L = 3.2
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 1, 1), color = GOLD, mat = "Metal", life = L })
		local pan = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1, 1), color = cP, mat = "Sand", life = L })
		local puff = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = PUFF, mat = "Fabric", life = L })
		local bow = S.part({ size = Vector3.new(1.4, 0.3, 0.6), color = RIBBON, mat = "Fabric", life = L })
		local st = { r = 0.5, pp = P + UP * 12, ps = 3, sq = 0 }
		S.loop(function(dt, t)
			if not pan.Parent then
				return false
			end
			rim.Size = Vector3.new(0.35, st.r + 0.6, st.r + 0.6)
			rim.CFrame = CFrame.new(P + UP * 0.12) * CFrame.Angles(0, 0, math.pi / 2)
			pan.Size = Vector3.new(0.4, st.r, st.r)
			pan.CFrame = CFrame.new(P + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2)
			puff.Size = Vector3.new(st.ps * (1 + 0.4 * st.sq), st.ps * (1 - 0.45 * st.sq), st.ps * (1 + 0.4 * st.sq))
			puff.CFrame = CFrame.new(st.pp)
			bow.CFrame = CFrame.new(st.pp + UP * (st.ps * (1 - 0.45 * st.sq) / 2 + 0.1)) * CFrame.Angles(0, t * 4, 0)
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.r = 0.5 + 9 * S.ease.back(a)
		end)
		S.say(P + UP * 8, "UN PO' DI CIPRIA?", RIBBON, 0.7)
		S.warn(P, 4.5, 1.0, c)
		-- tre rimbalzi del piumino attorno al nemico
		for i = 1, 3 do
			local t0 = 0.25 + (i - 1) * 0.35
			S.seq({
				{ t0, function()
					local ang = i * 2.1
					local to = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2.5 + UP * 1.7
					local from = st.pp
					S.anim(0.3, function(a)
						st.pp = from:Lerp(to, a) + UP * (5 * 4 * a * (1 - a))
					end, function()
						S.show("label", to + UP * (3 + i * 0.5), { tx = "POF!", c = RIBBON, size = 0.6 + i * 0.15 })
						S.show("smoke", to, { c = cP, n = 2 + i })
						if i >= 2 and u.alive then
							S.hit(u, P, 4.5, 2 * k, { knock = 0, fx = item.fx, bag = bag })
						end
					end)
				end },
			})
		end
		S.seq({
			{ 1.35, function()
				S.say(P + UP * 13, "UN ULTIMO TOCCO...", RIBBON, 0.7)
				S.warn(P, 4, 0.8, c)
				local from = st.pp
				S.anim(0.5, function(a)
					st.pp = from:Lerp(P + UP * 11, S.ease.out(a))
					st.ps = 3 + 5 * a
					st.r = 9.5 - 3 * a
				end)
				S.show("smoke", P + UP * 2, { c = cP, n = 4 })
			end },
			{ 1.95, function()
				local from = st.pp
				S.anim(0.2, function(a)
					st.pp = from:Lerp(P + UP * 3.2, a * a)
				end, function()
					if not u.alive then
						return
					end
					S.anim(0.12, function(a)
						st.sq = a
					end)
					S.show("label", P + UP * 8, { tx = "PUFFF!", c = RIBBON, size = 1.5 })
					S.show("smoke", P + UP * 2, { c = PUFF, n = 8 })
					S.shake(P, 0.3)
					local n, list = S.hit(u, P, 4, 9 * k, { knock = 6, stun = 0.5, fx = item.fx, bag = bag })
					for i = 1, n do
						S.status(list[i].u, "confuse", 1.5)
					end
				end)
			end },
			{ 2.45, function()
				local from = st.pp
				S.anim(0.3, function(a)
					st.sq = 1 - a
					st.pp = from:Lerp(P + UP * 9, S.ease.out(a))
				end)
				S.say(P + UP * 5, "TUTTO INCIPRIATO!", PUFF, 0.7)
				S.show("sparkle", P + UP * 3, { c = PUFF, n = 6 })
			end },
			{ 2.8, function()
				S.fade(rim, 0.4)
				S.fade(pan, 0.4)
				S.fade(puff, 0.4)
				S.fade(bow, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				powder(ps, item)
			end, "cipria")
		end,
	}
end
