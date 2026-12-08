-- FUOCO (stella A): accendi un fiammifero e la fiamma ti avvolge (cinematica). Diventi una torcia
-- vivente: tre fiamme ti girano attorno, corri piu' veloce e lasci impronte di fuoco (si accendono
-- dopo 0,5 s) che bruciano chi le pesta, e chi ti sta addosso brucia. Dopo qualche secondo
-- compare l'anello d'avviso (0,8 s) e scoppi in un anello di fiamme che si allarga fino a 16
-- studs; poi resti tutto fumante ("COFF COFF...").
return function(G, S)
	local ORANGE = Color3.fromRGB(255, 130, 30)
	local YELLOW = Color3.fromRGB(255, 220, 70)
	local DARKRED = Color3.fromRGB(120, 30, 10)
	local SMOKE = Color3.fromRGB(110, 110, 110)
	local UP = Vector3.new(0, 1, 0)

	local function fxOf(item)
		local t = {}
		for key, v in pairs(item.fx or {}) do
			if key ~= "shock" and key ~= "explode" and key ~= "earth" then
				t[key] = v
			end
		end
		t.fire = true
		return t
	end

	-- durata dell'idea (le idee custom vivono fino a rec.expires); kp resta solo come segnaposto locale
	local function keeper(rec, pos, secs)
		local p = S.part({ size = Vector3.new(0.2, 0.2, 0.2), pos = pos, transp = 1, life = secs + 2 })
		local own = S.owner(rec)
		local kp = {
			alive = true, root = p, pos = pos, height = 1, radius = 1, isBuild = true, untargetable = true,
			status = {}, buffs = {}, mods = { speed = 1, power = 1, armor = 0, jump = 1 },
			team = own and own.team, color = Color3.new(1, 1, 1), hp = 1, maxHp = 1,
		}
		rec.life = secs
		rec.expires = G.now() + secs
		return kp
	end

	local function run(rec, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local fx = fxOf(item)
		local c = G.fxColor(item.fx, ORANGE)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local ringR = 16 * sz
		local torchT = 0.7 + 5 * math.clamp(item.speedMul or 1, 0.7, 1.3)
		local hold = keeper(rec, G.pos(u), torchT + 3.2)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		rec.parts = {}

		-- 1) il fiammifero: compare in mano, sfrega e si accende
		local hand = G.pos(u) + dir * 1.6 + side * 0.9 + UP * 0.4
		local stick = S.part({ size = Vector3.new(0.15, 1.2, 0.15), pos = hand, color = Color3.fromRGB(230, 200, 140), life = 1.6 })
		local tip = S.part({ size = Vector3.new(0.35, 0.35, 0.35), pos = hand + UP * 0.7, shape = "Ball", color = Color3.fromRGB(200, 30, 30), life = 1.6 })
		S.say(stick, "SCRITCH!", YELLOW, 0.7)
		S.cine(u, {
			title = "TORCIA VIVENTE!",
			c = YELLOW,
			shots = {
				{ from = hand + dir * 2.5 + side * 1.2 + UP * 0.4, at = hand + UP * 0.6, t = 0.9, fov = 40 },
				{ from = G.pos(u) + dir * 9 - side * 5 + UP * 3, at = G.pos(u) + UP * 1, t = 1.1, fov = 60 },
			},
		})
		S.seq({
			{ 0.35, function()
				if tip.Parent then
					tip.Material = Enum.Material.Neon
					tip.Color = YELLOW
					tip.Size = Vector3.new(0.6, 0.9, 0.6)
				end
			end },
			{ 0.7, function()
				if stick.Parent then
					S.fade(stick, 0.3)
					S.fade(tip, 0.3)
				end
				if S.alive(rec) and u.alive then
					S.fx("nova", { c = c, pos = G.pos(u), r = 5 })
					S.say(u.model, "FWUUSH!", ORANGE, 0.9)
					G.buff(u, "speed", 1.25, torchT - 0.7)
				end
			end },
		})

		-- 2) la torcia: fiamme attorno, impronte di fuoco, chi ti tocca brucia
		local flames = {}
		local fcol = { c, YELLOW, Color3.fromRGB(255, 70, 20) }
		for i = 1, 3 do
			flames[i] = S.part({ size = Vector3.new(1.4, 2.2, 1.4) * sz, shape = "Ball", color = fcol[i], neon = true, transp = 1, life = 9 })
			rec.parts[#rec.parts + 1] = flames[i]
		end
		local prints = {}
		local lastPrint = G.pos(u)
		local printAt = 0
		local burnCd = {}
		local nearAt = 0
		local warned = false
		local blown = false
		local smoke = {}
		local endT = torchT + 2.6
		S.loop(function(dt, t)
			if not S.alive(rec) or not u.alive or t >= endT then
				for i = 1, #flames do
					if flames[i].Parent then
						S.fade(flames[i], 0.3)
					end
				end
				for i = 1, #smoke do
					if smoke[i].Parent then
						S.fade(smoke[i], 0.5)
					end
				end
				hold.alive = false
				return false
			end
			local me = G.pos(u)
			hold.root.CFrame = CFrame.new(me)
			-- fiamme che girano (piu' grandi quando sta per scoppiare)
			local grow = (warned and not blown) and 1.6 or 1
			for i = 1, #flames do
				local f = flames[i]
				if f.Parent then
					if t < 0.7 or blown then
						f.Transparency = 1
					else
						f.Transparency = 0.25 + 0.2 * math.sin(t * 17 + i)
						local a = t * 6 + i * (math.pi * 2 / 3)
						local r = 1.6 * grow
						local fl = 1 + 0.25 * math.sin(t * 23 + i * 2)
						f.Size = Vector3.new(1.3, 2.2 * fl, 1.3) * sz * grow
						f.CFrame = CFrame.new(me + Vector3.new(math.cos(a) * r, (i - 2) * 0.9 + math.sin(t * 9 + i) * 0.3, math.sin(a) * r))
					end
				end
			end
			if t >= 0.7 and t < torchT then
				-- impronte: si accendono 0,5 s dopo
				if t >= printAt and (me - lastPrint).Magnitude >= 1.8 and #prints < 14 then
					printAt = t + 0.3
					lastPrint = me
					local g = S.ground(me)
					local look = G.flatDir(g, g + (u.root.CFrame.LookVector))
					local fp = S.part({ size = Vector3.new(1.1, 0.15, 1.8), cf = CFrame.lookAt(g + UP * 0.08, g + UP * 0.08 + look), color = DARKRED, life = 3.2 })
					prints[#prints + 1] = { p = fp, pos = g, live = t + 0.5, lit = false }
				end
				-- chi ti sta addosso brucia (le fiamme si vedono)
				if t >= nearAt then
					nearAt = t + 0.3
					local list = G.targets(u.team, me, 4 * sz)
					for i = 1, #list do
						local o = list[i].u
						if t >= (burnCd[o] or 0) then
							burnCd[o] = t + 0.8
							S.hit(u, G.pos(o), 0.3, 2 * k, { fx = fx, knock = 15, bag = rec })
						end
					end
				end
			end
			for i = 1, #prints do
				local pr = prints[i]
				if pr.p.Parent then
					if not pr.lit and t >= pr.live then
						pr.lit = true
						pr.p.Material = Enum.Material.Neon
						pr.p.Color = c
					end
					if pr.lit then
						local list = G.targets(u.team, pr.pos, 1.6)
						for j = 1, #list do
							local o = list[j].u
							if t >= (burnCd[o] or 0) then
								burnCd[o] = t + 0.7
								S.hit(u, G.pos(o), 0.3, 3 * k, { fx = fx, knock = 10, bag = rec })
								S.say(G.pos(o) + UP * 2, "SCOTTA!", YELLOW, 0.6)
							end
						end
					end
				end
			end
			-- 3) avviso dello scoppio
			if not warned and t >= torchT then
				warned = true
				S.warn(S.ground(me), ringR, 0.8, c)
				S.say(u.model, "STO PER SCOPPIARE!", ORANGE, 0.8)
			end
			-- 4) anello di fiamme
			if not blown and t >= torchT + 0.8 then
				blown = true
				local g = S.ground(me)
				S.fx("nova", { big = true, c = c, pos = g, r = ringR })
				S.fx("blast", { c = c, pos = g, r = ringR })
				S.shake(g, 1.5)
				S.hit(u, me, ringR, 12 * k, { fx = fx, burn = 3, knock = 55, bag = rec })
				for i = 1, 8 do
					local a = (i / 8) * math.pi * 2
					local d = Vector3.new(math.cos(a), 0, math.sin(a))
					local ring = S.part({ size = Vector3.new(2.2, 3, 2.2) * sz, shape = "Ball", color = (i % 2 == 0) and c or YELLOW, neon = true, transp = 0.2, life = 1.2 })
					S.anim(0.45, function(a2)
						if ring.Parent then
							ring.CFrame = CFrame.new(g + UP * 1.2 + d * ringR * S.ease.out(a2))
							ring.Transparency = 0.2 + 0.7 * a2
						end
					end, function()
						S.remove(ring)
					end)
				end
				-- resta tutto fumante
				S.fx("cloud", { c = SMOKE, pos = me + UP * 2, r = 4, time = 2 })
				for i = 1, 2 do
					smoke[i] = S.part({ size = Vector3.new(1.6, 1.6, 1.6), shape = "Ball", color = SMOKE, transp = 0.4, life = 3 })
				end
				G.after(0.5, function()
					if u.alive and u.model then
						S.say(u.model, "COFF COFF...", Color3.fromRGB(200, 200, 200), 1.2)
					end
				end, "fuoco")
			end
			if blown then
				for i = 1, #smoke do
					local s = smoke[i]
					if s.Parent then
						local rise = ((t * 0.8 + i * 0.5) % 1)
						s.CFrame = CFrame.new(me + UP * (2.6 + rise * 2.5) + Vector3.new(math.sin(t * 3 + i) * 0.6, 0, math.cos(t * 2 + i) * 0.6))
						s.Transparency = 0.3 + 0.6 * rise
					end
				end
			end
			return true
		end, 12)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			run(rec, dir or S.dir(u))
		end,
		onEnd = function(rec)
			for _, p in ipairs(rec.parts or {}) do
				if p.Parent then
					S.fade(p, 0.3)
				end
			end
		end,
	}
end
