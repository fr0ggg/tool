-- TELAIO (stella S, build): la gabbia di fili tessuta al volo resta. In piu' attorno al nemico spunta un
-- TELAIO DA TESSITURA gigante, coi fili tesi dall'alto in basso e lui proprio in mezzo all'ordito. La
-- navetta di legno sfreccia da un lato all'altro attraverso i fili, "ZIP!" "ZAP!" "ZIP!" (prima si accende
-- la riga per terra), e a ogni passata cresce una riga colorata del tessuto. Poi dall'alto il pettine si
-- prepara, "E ORA... BATTI!", e cala giu' di colpo pressando la trama: "TUNK!". "TESSUTO FINITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local RED = Color3.fromRGB(200, 50, 50)
	local THREAD = Color3.fromRGB(245, 235, 210)
	local ROWS = { Color3.fromRGB(230, 80, 70), Color3.fromRGB(250, 200, 70), Color3.fromRGB(80, 160, 220) }
	local HW = 6

	local function go(rec, spot, u)
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or WOOD
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cR)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local L = 3.6
		local F = CFrame.fromMatrix(P, sd, UP)
		local frame = {}
		local function add(size, off, col, mat, neon)
			local p = S.part({ size = size, color = col, mat = mat, neon = neon, life = L, cf = F * CFrame.new(off) })
			frame[#frame + 1] = p
			return p
		end
		add(Vector3.new(0.8, 10, 0.8), Vector3.new(-HW, 5, 0), cW, "Wood")
		add(Vector3.new(0.8, 10, 0.8), Vector3.new(HW, 5, 0), cW, "Wood")
		add(Vector3.new(HW * 2 + 0.8, 0.7, 0.9), Vector3.new(0, 9.6, 0), cW, "Wood")
		add(Vector3.new(HW * 2 + 0.8, 0.7, 0.9), Vector3.new(0, 0.4, 0), cW, "Wood")
		for i = 1, 6 do
			add(Vector3.new(0.12, 9, 0.12), Vector3.new(-HW + i * (HW * 2 / 7), 5, 0), THREAD, nil, true)
		end
		for i = 1, #frame do
			frame[i].Transparency = 1
		end
		S.anim(0.3, function(a)
			for i = 1, #frame do
				if frame[i].Parent then
					frame[i].Transparency = 1 - a
				end
			end
		end)
		S.say(P + UP * 11, "SI TESSE!", cR, 0.6)
		local shuttle = S.part({ shape = "Ball", size = Vector3.new(2.4, 0.7, 0.8), color = cW, mat = "Wood", life = L, cf = F * CFrame.new(-HW, 3, 0) })
		local names = { "ZIP!", "ZAP!", "ZIP!" }
		for i = 1, 3 do
			local s = (i % 2 == 1) and 1 or -1
			local t0 = 0.6 + (i - 1) * 0.55
			S.seq({
				{ t0 - 0.55, function()
					S.part({ size = Vector3.new(HW * 2, 0.08, 1.2), color = c, neon = true, transp = 0.5, life = 0.6, cf = F * CFrame.new(0, 0.05, 0) })
					S.warn(P, 2.5, 0.55, c)
				end },
				{ t0, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local A = P - sd * HW * s + UP * 3
					local B = P + sd * HW * s + UP * 3
					local seen = {}
					local last = A
					S.show("label", P + UP * 6, { tx = names[i], c = cW, size = 0.8 })
					S.anim(0.2, function(a)
						local cur = A:Lerp(B, a)
						shuttle.CFrame = CFrame.lookAt(cur, cur + (B - A))  * CFrame.Angles(0, math.pi / 2, 0)
						S.sweep(u, last, cur, 2.4, 3 * k, { knock = 6, fx = item.fx, bag = rec }, seen)
						last = cur
					end, function()
						S.part({ size = Vector3.new(HW * 2 - 0.4, 0.75, 0.25), color = ROWS[i], mat = "Fabric", life = L - t0, cf = F * CFrame.new(0, 1.1 + (i - 1) * 0.8, 0) })
					end)
				end },
			})
		end
		local beater = add(Vector3.new(HW * 2 - 0.2, 0.6, 1.2), Vector3.new(0, 8.6, 0), cR, "Wood")
		S.seq({
			{ 2.0, function()
				S.say(beater, "E ORA... BATTI!", cR, 0.6)
				S.warn(P, 3.5, 0.6, c)
				S.anim(0.4, function(a)
					beater.CFrame = F * CFrame.new(0, 8.6 + a * 0.6, 0)
				end)
			end },
			{ 2.6, function()
				S.anim(0.12, function(a)
					beater.CFrame = F * CFrame.new(0, 9.2 - a * 6.6, 0)
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "TUNK!", c = cR, size = 1.3 })
					S.fx("thud", { pos = P, r = 3 })
					S.hit(u, P, 3.5, 8 * k, { knock = 14, stun = 0.6, fx = item.fx, bag = rec })
				end)
			end },
			{ 3.0, function()
				S.say(P + UP * 11, "TESSUTO FINITO!", cW, 0.6)
				for i = 1, #frame do
					if frame[i].Parent then
						S.fade(frame[i], 0.4)
					end
				end
				S.fade(shuttle, 0.3)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, u)
				end
			end, "telaio")
		end,
	}
end
