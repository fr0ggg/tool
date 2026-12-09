-- SERVIZIO IN CAMERA (stella P, summon): il cameriere col vassoio d'argento ti cura mentre combatti, come
-- sempre. Ogni tanto pero' si ferma, "SERVIZIO IN CAMERA!", e davanti al nemico spunta un PORTAUOVO gigante
-- con un uovo alla coque. Un cucchiaino d'argento bussa sul guscio come a una porta: "TOC... TOC...
-- COLAZIONE!" (il cerchio e' l'avviso). Alla terza bussata la calotta del guscio salta via e atterra in testa
-- al nemico come un cappellino: "CAPPELLINO!", stordito. Il cucchiaino ci bussa sopra, "TOC TOC!", e il
-- cameriere fa l'inchino: "BUON APPETITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local EGG = Color3.fromRGB(250, 240, 220)
	local SILVER = Color3.fromRGB(200, 205, 215)

	local function breakfast(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or Color3.fromRGB(245, 245, 245)
		local cN = item.colors[2] or Color3.fromRGB(30, 30, 35)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 215, 90))
		S.hold(me, 3)
		local start = S.ground(G.pos(me))
		local P = S.ground(G.pos(t))
		local d = G.flatDir(start, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local E = S.ground(P - d * 3.4)
		local L = 3.4
		local cup = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 2.4, 2.4), color = cW, life = L })
		local foot = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.8, 2.8), color = cN, life = L })
		local egg = S.part({ shape = "Ball", size = Vector3.new(2.2, 3, 2.2), color = EGG, life = L })
		local cap = S.part({ shape = "Ball", size = Vector3.new(1.7, 1, 1.7), color = EGG, life = L })
		local spoon = S.part({ size = Vector3.new(0.25, 0.25, 2.4), color = SILVER, mat = "Metal", life = L })
		local bowl = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.3, 1), color = SILVER, mat = "Metal", life = L })
		local st = { rise = 3, tap = 0, capOn = true, sp = E + UP * 5 - d * 1.5, follow = nil }
		S.loop(function()
			if not (cup.Parent and spoon.Parent) then
				return false
			end
			local b = E - UP * st.rise
			foot.CFrame = CFrame.new(b + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2)
			cup.CFrame = CFrame.new(b + UP * 1.2) * CFrame.Angles(0, 0, math.pi / 2)
			egg.CFrame = CFrame.new(b + UP * 3)
			if st.capOn then
				cap.CFrame = CFrame.new(b + UP * 4.4)
			elseif st.follow then
				if st.follow.alive then
					cap.CFrame = CFrame.new(G.pos(st.follow) + UP * 3)
					st.sp = G.pos(st.follow) + UP * 5.5 - d * 1.2
				end
			end
			local tip = st.sp - UP * st.tap * 1.1
			local cf = CFrame.lookAt(tip + d * 1.2 + UP * 0.6, tip)
			spoon.CFrame = cf
			bowl.CFrame = cf * CFrame.new(0, 0, -1.4)
			return true
		end, L)
		S.anim(0.3, function(a)
			st.rise = 3 * (1 - S.ease.back(a))
		end)
		S.say(model, "SERVIZIO IN CAMERA!", cW, 0.8)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(-110), 0, 0), 0.3)
		S.warn(P, 3.4, 1.6, c)
		local function knock(at, word)
			G.after(at, function()
				S.anim(0.1, function(a)
					st.tap = a
				end, function()
					S.anim(0.15, function(a)
						st.tap = 1 - a
					end)
				end)
				S.show("label", st.sp + UP * 1.5, { tx = word, c = SILVER, size = 0.7 })
			end, "servizio toc")
		end
		knock(0.5, "TOC...")
		knock(0.85, "TOC...")
		knock(1.2, "COLAZIONE!")
		G.after(1.3, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			st.capOn = false
			S.show("label", E + UP * 6, { tx = "CRAC!", c = EGG, size = 0.8 })
			S.fly(cap, cap.Position, P + UP * 3, 0.5, 4, nil, 2)
		end, "servizio calotta")
		G.after(1.85, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.show("label", P + UP * 6, { tx = "CAPPELLINO!", c = c, size = 1.1 })
			local _, list = S.hit(me, P, 3.4, 6 * k, { knock = 2, stun = 0.9, fx = item.fx, bag = rec })
			if list and list[1] then
				st.follow = list[1].u
				S.warn(G.pos(list[1].u), 3, 0.6, c)
			end
		end, "servizio cappellino")
		local function bonk(at)
			G.after(at, function()
				local v = st.follow
				if not (S.alive(rec) and me.alive and v and v.alive) then
					return
				end
				S.anim(0.1, function(a)
					st.tap = a * 1.6
				end, function()
					S.anim(0.12, function(a)
						st.tap = 1.6 * (1 - a)
					end)
				end)
				S.show("label", G.pos(v) + UP * 6, { tx = "TOC!", c = SILVER, size = 0.8 })
				S.hitOne(me, v, 2 * k, { knock = 0, stun = 0.3, fx = item.fx, bag = rec })
			end, "servizio bussa")
		end
		bonk(2.45)
		bonk(2.7)
		G.after(2.85, function()
			if model.Parent then
				S.pose(model, "ArmR", CFrame.new(), 0.3)
				S.say(model, "BUON APPETITO!", cW, 0.7)
			end
			S.fade(cup, 0.4)
			S.fade(foot, 0.4)
			S.fade(egg, 0.4)
			S.fade(cap, 0.4)
			S.fade(spoon, 0.4)
			S.fade(bowl, 0.4)
		end, "servizio fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 7,
				range = 26,
				pause = 3,
				next = G.now() + 0.4,
				fn = function(me, t)
					return breakfast(me, t, rec)
				end,
			}
		end,
	}
end
