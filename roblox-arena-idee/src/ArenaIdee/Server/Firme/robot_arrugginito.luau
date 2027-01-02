-- ROBOT ARRUGGINITO (stella N, summon): il vecchio robot cigola, va pianissimo e non cade mai, come sempre.
-- Ogni tanto pero' prova a tirare un pugno: alza il braccio a scatti, "CRIK!... CRIK!... CRIIIK!", tanto e'
-- arrugginito (il cerchio sotto il nemico e' l'avviso). Al terzo scatto il bullone della spalla salta e
-- il BRACCIO SI STACCA: vola fino al nemico e gli cade in testa, "SBONK!", in una nuvola di scaglie di
-- ruggine. "...IL MIO BRACCIO." Il braccio torna indietro saltellando da solo, "TOC TOC TOC", e si riattacca.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUST = Color3.fromRGB(170, 85, 40)
	local BROWN = Color3.fromRGB(110, 70, 45)

	-- nasconde/mostra il braccio vero (se il modello ha il giunto ArmR)
	local function armPart(model)
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("Motor6D") and d.Name == "ArmR" then
				return d.Part1
			end
		end
		return nil
	end

	local function punch(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cR = item.colors[1] or RUST
		local cB = item.colors[2] or BROWN
		local c = G.fxColor(item.fx, cR)
		S.hold(me, 3.2)
		local T = S.ground(G.pos(t))
		me.facing = G.flatDir(me.pos, T)
		local h = math.clamp(me.height or 6, 3, 12)
		S.warn(T, 4.5, 1.35, c)
		local words = { "CRIK!", "CRIK!", "CRIIIK!" }
		for i = 1, 3 do
			S.seq({ { (i - 1) * 0.4, function()
				if not (me.alive and model.Parent) then
					return
				end
				S.pose(model, "ArmR", CFrame.Angles(math.rad(-40 * i), 0, 0), 0.08)
				S.say(model, words[i], cR, 0.35)
				S.show("props", me.pos + UP * h * 0.8, { mode = "wedge", c = cR, n = 3, size = 0.25 })
			end } })
		end
		S.seq({
			{ 1.2, function()
				if not (me.alive and S.alive(rec) and model.Parent) then
					return
				end
				S.show("label", me.pos + UP * (h + 2), { tx = "PING!", c = cB, size = 0.8 })
				local real = armPart(model)
				if real and real:IsA("BasePart") then
					local old = real.Transparency
					real.Transparency = 1
					G.after(1.85, function()
						if real.Parent then
							real.Transparency = old
						end
					end, "braccio torna")
				end
				local shoulder = me.pos + UP * (h * 0.75) + Vector3.new(-me.facing.Z, 0, me.facing.X) * (h * 0.25)
				local arm = S.part({ shape = "Cylinder", size = Vector3.new(h * 0.45, 0.9, 0.9), color = cR, mat = "CorrodedMetal", life = 2.4 })
				local fist = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = cB, mat = "CorrodedMetal", life = 2.4 })
				local st = { pos = shoulder, rot = 0 }
				S.loop(function(dt)
					if not arm.Parent then
						return false
					end
					local cf = CFrame.new(st.pos) * CFrame.Angles(0, 0, st.rot)
					arm.CFrame = cf
					fist.CFrame = cf * CFrame.new(h * 0.25, 0, 0)
					return true
				end, 2.4)
				local land = T + UP * 1
				S.anim(0.3, function(a)
					st.pos = shoulder:Lerp(land, a) + UP * math.sin(a * math.pi) * 4
					st.rot = a * 8
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", T + UP * 6, { tx = "SBONK!", c = cR, size = 1.3 })
					S.show("props", T + UP, { mode = "wedge", c = cR, c2 = cB, n = 10, size = 0.35 })
					S.fx("poof", { c = cR, pos = T + UP, r = 3 })
					local _, list = S.hit(me, T, 4.5, 10 * k, { knock = 14, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "slow", 1.5)
					end
				end)
				S.seq({
					{ 0.6, function()
						if model.Parent then
							S.say(model, "...IL MIO BRACCIO.", cB, 0.8)
						end
					end },
					{ 0.9, function()
						if not (arm.Parent and me.alive) then
							S.remove(arm)
							S.remove(fist)
							return
						end
						local from = st.pos
						local to = me.pos + UP * (h * 0.75)
						S.anim(0.9, function(a)
							local hop = math.abs(math.sin(a * math.pi * 3)) * 2
							st.pos = from:Lerp(to, a) + UP * hop
							st.rot = 8 + a * 0.5
						end, function()
							S.say(model, "TOC TOC TOC... CLAC!", cR, 0.6)
							S.remove(arm)
							S.remove(fist)
							if model.Parent then
								S.pose(model, "ArmR", CFrame.new(), 0.3)
							end
						end)
					end },
				})
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = { every = 7, range = 24, pause = 3, next = G.now() + 0.6, fn = function(me, t)
				return punch(me, t, rec)
			end }
		end,
	}
end
