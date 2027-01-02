-- DILOFOSAURO (stella I, summon): sputa veleno come sempre. Ogni tanto si ferma e fa la PARATA con la
-- doppia cresta sulla testa: le due creste lampeggiano a turno, rosso e giallo, "TIC-TAC! TIC-TAC!",
-- mentre dondola la testa. Il nemico resta incantato a guardarle ("...CHE BEI COLORI") e sotto di lui si
-- accende il cerchio. Poi "PTUH!": un grosso sputo appiccicoso ad arco gli crea attorno una pozza velenosa
-- che lo incolla, e chi resta nella pozza continua a pizzicare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)

	local function parade(me, t, rec)
		local model = me.model
		if me.parading or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[3] or Color3.fromRGB(230, 50, 40)
		local cB = item.colors[2] or Color3.fromRGB(255, 220, 50)
		local goo = G.fxColor(item.fx, Color3.fromRGB(120, 220, 60))
		local hgt = S.height(model)
		me.parading = true
		S.hold(me, 2.8)
		me.facing = G.flatDir(G.pos(me), G.pos(t))
		-- le due creste sulla testa
		local crest = {}
		for i = 1, 2 do
			crest[i] = S.part({ size = Vector3.new(0.12, 0.7, 1.3) * (hgt / 4), color = cA, neon = true, life = 2.6 })
		end
		local st = { bob = 0 }
		S.loop(function(dt, tt)
			if not (crest[1].Parent and me.alive and model.Parent) then
				return false
			end
			local f = me.facing or Vector3.new(0, 0, -1)
			local sd = Vector3.new(-f.Z, 0, f.X)
			local headP = G.pos(me) + UP * hgt * 0.85 + f * hgt * 0.4 + sd * math.sin(tt * 9) * 0.3 * st.bob
			local flip = math.floor(tt / 0.18) % 2 == 0
			for i = 1, 2 do
				local p = headP + sd * ((i == 1) and 0.2 or -0.2) * (hgt / 4)
				crest[i].CFrame = CFrame.lookAt(p, p + f)
				crest[i].Color = ((i == 1) == flip) and cA or cB
			end
			return tt < 2.5
		end, 2.6)
		S.say(model, "TIC-TAC! TIC-TAC!", cB, 0.8)
		S.anim(0.3, function(a)
			st.bob = a
		end)
		local P
		S.seq({
			-- il nemico resta incantato
			{ 0.4, function()
				if not (me.alive and t.alive and S.alive(rec)) then
					return
				end
				P = S.ground(G.pos(t))
				S.warn(P, 3.4, 0.7, goo)
				S.show("glyphs", t.model, { tx = "@", c = cB, n = 4, mode = "swirl" })
				S.say(t.model, "...CHE BEI COLORI", cB, 0.8)
				S.status(t, "slow", 1)
			end },
			-- lo sputo ad arco
			{ 0.55, function()
				if not (P and me.alive and S.alive(rec) and model.Parent) then
					return
				end
				st.bob = 0
				S.pose(model, "Jaw", CFrame.Angles(math.rad(40), 0, 0), 0.1)
				S.say(model, "PTUH!", goo, 0.5)
				local blob = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = goo, mat = "Glass", transp = 0.2, life = 1.2 })
				local from = G.pos(me) + UP * hgt * 0.8 + me.facing * hgt * 0.5
				S.fly(blob, from, P + UP * 0.5, 0.45, 5, function()
					S.remove(blob)
					S.pose(model, "Jaw", CFrame.new(), 0.2)
					if not S.alive(rec) then
						return
					end
					S.show("label", P + UP * 5, { tx = "SPLAT!", c = goo, size = 1.1 })
					S.show("props", P + UP, { c = goo, n = 6, mode = "ball" })
					local _, list = S.hit(me, P, 3.4, 8 * k, { knock = 5, slow = 2, fx = item.fx, bag = rec })
					for j = 1, #list do
						S.status(list[j].u, "glue", 1.2)
					end
					local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 7, 7), color = goo, transp = 0.35, mat = "Glass", life = 2,
						cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
					G.after(1.4, function()
						S.fade(pool, 0.5)
					end, "dilofosauro pozza")
				end)
			end },
			-- chi resta nella pozza pizzica ancora
			{ 1.9, function()
				if P and me.alive and S.alive(rec) then
					S.hit(me, P, 3.4, 3 * k, { knock = 10, fx = item.fx, bag = rec })
				end
			end },
			{ 2.7, function()
				me.parading = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 2.4,
				next = G.now() + 0.4,
				fn = function(me, t)
					return parade(me, t, rec)
				end,
			}
		end,
	}
end
