-- PIANTA CARNIVORA (stella C): la pianta morde come sempre, ma ogni tanto fa l'AGGUATO: "SLURP..." e
-- sprofonda nel terreno; una montagnola di terra corre sotto il nemico (cerchio verde che trema). Dal
-- suolo si spalancano due fauci giganti con i denti bianchi e si chiudono: "GNAM!", il nemico resta
-- inghiottito e la bocca si gonfia e mastica. Poi la bocca lo risputa lontano con un rutto ("BURP!",
-- sbuffo verde) e la pianta rispunta li'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(80, 170, 60)
	local RED = Color3.fromRGB(200, 40, 60)
	local TOOTH = Color3.fromRGB(250, 250, 235)
	local DIRT = Color3.fromRGB(115, 80, 50)

	local function ambush(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GREEN)
		local h = me.height or 4
		local sz = math.clamp(item.size or 1, 0.8, 1.6)
		S.hold(me, 3.4)
		S.say(model, "SLURP...", c, 0.8)
		local home = me.pos
		local tp = S.ground(G.pos(t))
		S.warn(tp, 3.5 * sz, 1, c)
		-- 1) sprofonda (nessuno la puo' colpire mentre e' sottoterra)
		S.anim(0.4, function(a)
			if me.alive then
				me.hover = -h * 1.2 * a
			end
		end, function()
			if me.alive then
				me.untargetable = true
			end
		end)
		S.fx("poof", { pos = home, r = 2.5, c = DIRT })
		-- la montagnola corre sotto il nemico
		local mound = S.part({ shape = "Ball", size = Vector3.new(2.4, 1.2, 2.4), color = DIRT, mat = "Ground", life = 1.2 })
		S.anim(0.6, function(a)
			if mound.Parent then
				mound.CFrame = CFrame.new(home:Lerp(tp, a)) * CFrame.Angles(0, a * 6, 0)
			end
		end, function()
			S.remove(mound)
			S.shake(tp, 0.8)
		end)

		-- 2) le fauci escono e si chiudono
		local jaws, teeth = {}, {}
		local W = 3.6 * sz
		local open = 1
		local bulge = 0
		local function drawJaws()
			local base = CFrame.new(tp + UP * 0.2)
			for i = 1, 2 do
				local s = i == 1 and 1 or -1
				local ang = s * (0.15 + 0.9 * open)
				local cf = base * CFrame.Angles(0, 0, ang) * CFrame.new(0, W * 0.5, 0)
				if jaws[i] and jaws[i].Parent then
					jaws[i].Size = Vector3.new(0.8 + bulge, W, W * 0.9 + bulge)
					jaws[i].CFrame = cf * CFrame.new(s * 0.4, 0, 0)
				end
				for j = 1, 3 do
					local tt = teeth[(i - 1) * 3 + j]
					if tt and tt.Parent then
						tt.CFrame = cf * CFrame.new(-s * 0.1, W * 0.35, (j - 2) * W * 0.28) * CFrame.Angles(0, 0, s * math.pi / 2)
					end
				end
			end
		end
		S.seq({
			{ 1, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				me.pos = tp
				for i = 1, 2 do
					jaws[i] = S.part({ size = Vector3.new(0.8, W, W * 0.9), color = i == 1 and GREEN or GREEN:Lerp(RED, 0.2), mat = "Grass", life = 2.6 })
				end
				for j = 1, 6 do
					teeth[j] = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.6, 0.5), color = TOOTH, life = 2.6 })
				end
				S.fx("uproot", { pos = tp, r = 3 })
				local caught = {}
				S.anim(0.15, function(a)
					open = 1 - a
					drawJaws()
				end, function()
					local list = G.targets(me.team, tp, 3.5 * sz)
					for i = 1, #list do
						caught[#caught + 1] = list[i].u
						S.status(list[i].u, "grab", 1.2, 1, me)
					end
					S.hit(me, tp, 3.5 * sz, 10 * k, { knock = 0, fx = item.fx, bag = rec })
					S.show("label", tp + UP * 4, { tx = "GNAM!", c = RED })
					-- mastica
					S.anim(1, function(a)
						bulge = math.abs(math.sin(a * math.pi * 4)) * 0.8
						open = 0.05 + math.abs(math.sin(a * math.pi * 4)) * 0.08
						drawJaws()
					end, function()
						-- 3) lo risputa con un rutto
						open = 0.9
						bulge = 0
						drawJaws()
						S.show("label", tp + UP * 5, { tx = "BURP!", c = c })
						S.show("smoke", tp + UP * 2, { c = Color3.fromRGB(150, 220, 90), n = 6 })
						for i = 1, #caught do
							local o = caught[i]
							if o.alive then
								G.knock(o, G.flatDir(tp, G.pos(o) + Vector3.new(0.3, 0, 0.3)) * 60 + UP * 60)
								S.hitOne(me, o, 6 * k, { knock = 0, bag = rec })
							end
						end
						S.seq({
							{ 0.3, function()
								for i = 1, 2 do
									S.remove(jaws[i])
								end
								for j = 1, 6 do
									S.remove(teeth[j])
								end
							end },
						})
					end)
				end)
			end },
			-- 4) la pianta rispunta dove ha morso
			{ 2.7, function()
				if not me.alive then
					return
				end
				me.untargetable = nil
				S.fx("poof", { pos = me.pos, r = 2.5, c = DIRT })
				local from = me.hover or 0
				S.anim(0.4, function(a)
					if me.alive then
						me.hover = from * (1 - S.ease.back(a))
					end
				end, function()
					if me.alive then
						me.hover = 0
					end
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 26,
				pause = 3,
				fn = function(me, t)
					return ambush(me, t, rec)
				end,
			}
		end,
	}
end
