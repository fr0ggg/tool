-- ANELLO DEL POTERE (stella H, potenziamento): i colpi quasi doppi restano. In piu' l'anello ti scivola dal dito
-- e diventa un PORTALE d'oro davanti a te; un secondo anello uguale si apre accanto al nemico (il cerchio e'
-- l'avviso). Tiri un pugno dentro il tuo anello... e dall'altro esce un PUGNO D'ORO gigante: "PUGNO!". Ma
-- l'anello raddoppia tutto: il secondo pugno esce grande il doppio, "E DOPPIO!", e lo spedisce lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(245, 195, 60)
	local N = 8

	local function ring(r, gold)
		local segs = {}
		for i = 1, N do
			segs[i] = S.part({ size = Vector3.new(0.6, 1.9 * r * math.pi / N, 0.6), color = gold, mat = "Metal", life = 3.2 })
		end
		return segs
	end
	local function put(segs, cf, r, s)
		for i = 1, N do
			if segs[i].Parent then
				segs[i].Size = Vector3.new(0.6, 1.9 * r * s * math.pi / N, 0.6)
				segs[i].CFrame = cf * CFrame.Angles(0, 0, i * 2 * math.pi / N) * CFrame.new(r * s, 0, 0)
			end
		end
	end

	local function portal(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local gold = item.colors[1] or GOLD
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(255, 120, 40))
		local R = 2.6 * math.clamp(item.size or 1, 0.8, 1.4)
		local me = G.pos(u)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(me, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u)
		end
		local A = me + d * 3 + UP * 1
		local B = P - d * 6 + UP * 2.5
		local rA, rB = ring(R, gold), ring(R * 1.4, gold)
		local st = { s = 0.1, sB = 0.1, fist = nil }
		local fA = S.face(A, d)
		local fB = S.face(B, d)
		S.loop(function()
			if not rA[1].Parent then
				return false
			end
			put(rA, fA, R, st.s)
			put(rB, fB, R * 1.4, st.sB)
			return u.alive
		end, 3.2)
		S.say(u.model, "PORTALE!", gold, 0.6)
		S.anim(0.35, function(a)
			st.s = 0.1 + 0.9 * S.ease.back(a)
			st.sB = st.s
		end)
		S.warn(P, 4, 0.85, c)
		local function punch(at, size, dmg, word, opts)
			local fist = S.part({ shape = "Ball", size = Vector3.new(size, size * 0.85, size), color = gold, mat = "Metal", transp = 1, life = 3 })
			local arm = S.part({ shape = "Cylinder", size = Vector3.new(1, size * 0.6, size * 0.6), color = gold, mat = "Metal", transp = 1, life = 3 })
			S.seq({
				{ at - 0.3, function()
					-- il tuo pugno entra nel tuo anello
					local mini = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = gold, life = 0.4 })
					S.fly(mini, me + UP * 1.5, A, 0.25, 0, function()
						S.remove(mini)
						S.show("ring", A, { c = gold, r = R })
					end)
				end },
				{ at, function()
					if not (u.alive and fist.Parent) then
						return
					end
					fist.Transparency = 0
					arm.Transparency = 0
					local seen, prev = {}, B
					S.anim(0.15, function(a)
						local tip = B:Lerp(P + UP * 1.5 - d * (size * 0.3), S.ease.out(a))
						fist.CFrame = S.face(tip, d)
						local len = (tip - B).Magnitude
						arm.Size = Vector3.new(math.max(0.2, len), size * 0.6, size * 0.6)
						arm.CFrame = S.face((tip + B) / 2, d) * CFrame.Angles(0, math.pi / 2, 0)
						S.sweep(u, prev, tip, size * 0.5, dmg * k, opts, seen)
						prev = tip
					end, function()
						S.show("label", P + UP * (5 + size * 0.4), { tx = word, c = gold, size = 0.8 + size * 0.12 })
						S.fx("blast", { c = c, pos = P + UP, r = size })
						opts.skip = seen
						S.hit(u, P, 4, dmg * k, opts)
						local p0 = fist.Position
						S.anim(0.3, function(a)
							if fist.Parent then
								local tip = p0:Lerp(B, a)
								fist.CFrame = S.face(tip, d)
								local len = (tip - B).Magnitude
								arm.Size = Vector3.new(math.max(0.2, len), size * 0.6, size * 0.6)
								arm.CFrame = S.face((tip + B) / 2, d) * CFrame.Angles(0, math.pi / 2, 0)
							end
						end, function()
							S.remove(fist)
							S.remove(arm)
						end)
					end)
				end },
			})
		end
		punch(0.95, 2.4, 4, "PUGNO!", { knock = 6, stun = 0.3, fx = item.fx, bag = bag })
		S.seq({
			{ 1.3, function()
				S.say(B + UP * 3, "E DOPPIO!", gold, 0.6)
				S.warn(P, 4.5, 0.75, c)
				S.anim(0.3, function(a)
					st.sB = 1 + 0.6 * S.ease.back(a)
				end)
			end },
			{ 2.4, function()
				S.anim(0.4, function(a)
					st.s = 1 - a * 0.9
					st.sB = 1.6 * (1 - a * 0.95)
				end, function()
					for i = 1, N do
						S.remove(rA[i])
						S.remove(rB[i])
					end
					if u.alive then
						S.show("sparkle", u, { c = gold, n = 8 })
					end
				end)
			end },
		})
		punch(2.05, 4.6, 9, "E DOPPIO!", { knock = 32, up = 8, stun = 0.6, fx = item.fx, bag = bag })
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				portal(ps, item)
			end, "anello potere")
		end,
	}
end
