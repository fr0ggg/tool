-- LAVANDA (stella Q, aura): il profumo di lavanda che rilassa e ti cura resta. In piu' il profumo vola dal
-- nemico e gli regala un MASSAGGIO RILASSANTE: dietro di lui compaiono due manone lilla che gli impastano le
-- spalle, "RILASSATI...", e un rametto di lavanda gli spunta dietro l'orecchio. Il profumo e' cosi' dolce che
-- si addormenta in piedi ("ZZZ"), poi arrivano i colpetti del massaggio, "TAC TAC TAC!", e per finire una
-- bella pacca sulla schiena (il cerchio avvisa): "ECCO FATTO!", e lui vola via rilassatissimo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LILAC = Color3.fromRGB(190, 160, 235)
	local PURPLE = Color3.fromRGB(130, 80, 200)
	local STEM = Color3.fromRGB(110, 150, 100)

	local function massage(ps, item)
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
		local cL = item.colors[1] or LILAC
		local cP = item.colors[2] or PURPLE
		local c = G.fxColor(item.fx, cP)
		local L = 3.2
		local st = { P = G.pos(e), knead = 0, tap = 0, pat = 0, on = true }
		local handL = S.part({ size = Vector3.new(1.4, 0.8, 2), color = cL, mat = "Fabric", life = L })
		local handR = S.part({ size = Vector3.new(1.4, 0.8, 2), color = cL, mat = "Fabric", life = L })
		local sprig = S.part({ size = Vector3.new(0.2, 1.6, 0.2), color = STEM, life = L })
		local tip = S.part({ size = Vector3.new(0.45, 0.9, 0.45), color = cP, mat = "Pebble", life = L })
		S.loop(function(dt, t)
			if not (st.on and handL.Parent) then
				return false
			end
			if e.alive and not st.lock then
				st.P = G.pos(e)
			end
			local d = G.flatDir(G.pos(u), st.P)
			if d.Magnitude < 0.1 then
				d = Vector3.new(0, 0, -1)
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			local sh = st.P + UP * 1.6 + d * (1.2 + st.pat * 1.5)
			local kn = math.sin(t * 9) * 0.35 * st.knead
			local tp = math.abs(math.sin(t * 22)) * 0.6 * st.tap
			handL.CFrame = CFrame.lookAt(sh + side * 1.1 + UP * (kn + tp), st.P + side * 1.1) * CFrame.Angles(0.3, 0, 0)
			handR.CFrame = CFrame.lookAt(sh - side * 1.1 + UP * (-kn + tp), st.P - side * 1.1) * CFrame.Angles(0.3, 0, 0)
			local ear = st.P + UP * 3 + side * 1
			sprig.CFrame = CFrame.new(ear) * CFrame.Angles(0, 0, -0.4)
			tip.CFrame = sprig.CFrame * CFrame.new(0, 1.1, 0)
			return true
		end, L)
		S.show("beamto", st.P + UP * 3, { from = G.pos(u) + UP * 3, c = cL })
		S.say(handL, "RILASSATI...", cL, 0.9)
		S.anim(0.3, function(a)
			st.knead = a
		end)
		S.warn(S.ground(st.P), 3.4, 0.6, c)
		S.seq({
			{ 0.6, function()
				if not u.alive then
					return
				end
				local Q = S.ground(st.P)
				local _, list = S.hit(u, Q, 3.4, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
				for j = 1, #list do
					S.status(list[j].u, "sleep", 1, 1, u)
					S.show("glyphs", list[j].u, { tx = "ZZZ", c = cL, n = 5 })
				end
				S.warn(Q, 3.4, 0.5, c)
			end },
			{ 0.8, function()
				st.knead = 0
				st.tap = 1
				S.show("label", st.P + UP * 6, { tx = "TAC TAC TAC!", c = cP, size = 1 })
			end },
			{ 1.1, function()
				if u.alive then
					S.hit(u, S.ground(st.P), 3.4, 2 * k, { knock = 0, fx = item.fx, bag = bag })
				end
			end },
			{ 1.3, function()
				st.tap = 0
				st.lock = true
				S.warn(S.ground(st.P), 3.6, 0.6, c)
				S.anim(0.5, function(a)
					st.pat = a
				end)
			end },
			{ 1.9, function()
				S.anim(0.12, function(a)
					st.pat = 1 - 1.6 * a
				end)
				if not u.alive then
					return
				end
				local Q = S.ground(st.P)
				S.show("label", Q + UP * 7, { tx = "ECCO FATTO!", c = cL, size = 1.3 })
				S.show("smoke", Q + UP * 2, { c = cL, n = 8, r = 3 })
				S.hit(u, Q, 3.6, 8 * k, { knock = 28, up = 12, fx = item.fx, bag = bag })
			end },
			{ 2.3, function()
				st.on = false
				S.fade(handL, 0.4)
				S.fade(handR, 0.4)
				S.fade(sprig, 0.4)
				S.fade(tip, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				massage(ps, item)
			end, "lavanda")
		end,
	}
end
